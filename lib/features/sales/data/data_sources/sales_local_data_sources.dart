
import 'package:market/features/products/data/data_sources/products_local_data_source.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/products/data/models/product_operation_model.dart';
import 'package:market/features/sales/data/models/sale_model.dart';
import 'package:market/global/database.dart';
import 'package:market/global/global_methods.dart';
import 'package:market/global/use_cases.dart';

// each sale has one product invoice number
// each invoice has just id and dateTime
// so we get invoices, and then for each invoice we will get products

abstract class SalesLocalDataSources {
  Future<void> addSale(SaleModel saleModel,bool isReturn);

  Future<List<SaleModel>?> getSalesInvoice(int invoiceNumber);

  Future<List<SaleModel>?> getReturnSalesInvoice(int invoiceNumber);

  Future<List<SaleModel>?> getSalesProduct(int productId);

  Future<List<ProductOperationModel>?> getSalesOperations(int productId);


  Future<void> updateSale(SaleModel saleModel);

  Future<void> deleteInvoiceSales(int invoiceId);
}

class SalesLocalDataSourceImplementation implements SalesLocalDataSources {
  ProductsLocalDataSource productsLocalDataSource =
      ProductsLocalDataSourceImplementation();

  @override
  Future<void> addSale(SaleModel saleModel, bool isReturn) async {
    try {
      ProductModel? productModel = await productsLocalDataSource.searchProductId(
        saleModel.productId,
      );
      if(isReturn) {
        productModel?.quantity += saleModel.quantity;
        productModel?.quantity=splitFun(productModel.quantity);

        await database.transaction(
              (txn) => txn.insert(
            'returnSales',
            saleModel.toJson(),
          ),
        );
      }
      else{
        productModel?.quantity -= saleModel.quantity;
        productModel?.quantity=splitFun(productModel.quantity);
        await database.transaction(
              (txn) => txn.insert(
            'salesNew',
            saleModel.toJson(),
          ),
        );
      }
      productsLocalDataSource.updateProduct(productModel!,);

    } catch (error) {
      print(error);
    }
  }



  @override
  Future<List<SaleModel>?> getSalesInvoice(int invoiceNumber) async {
    try {
      final value = await database
          .rawQuery('select * from salesNew where saleInvoice = \'$invoiceNumber\'');
      return value.map<SaleModel>((element) {
        return SaleModel.fromJson(element);
      }).toList();
    } catch (error) {
      print(error);
    }
    return null;
  }

  @override
  Future<void> updateSale(SaleModel saleModel) async {
    try {
      database.rawUpdate('update salesNew set '
          'quantity=${saleModel.quantity},'
          'price=${saleModel.price} '
          'where id=${saleModel.id}');
    } catch (error) {
      print(error);
    }
  }

  @override
  Future<void> deleteInvoiceSales(int invoiceId) async {
    try {
      List<SaleModel>? sales = await getSalesInvoice(invoiceId);
      sales?.forEach(
        (element) async {
          ProductModel? productModel =
              await productsLocalDataSource.searchProductId(element.productId);
          productModel?.quantity += element.quantity;
          productsLocalDataSource.updateProduct(productModel!,);
        },
      );
      await database.rawDelete(
        'delete from salesNew where saleInvoice = $invoiceId',
      );
    } catch (error) {
      print(error);
    }
  }

  @override
  Future<List<SaleModel>?> getSalesProduct(int productId) async {
    try {
      final value = await database
          .rawQuery('select * from salesNew where productId = \'$productId\'');

      return value.map<SaleModel>((element) {
        return SaleModel.fromJson(element);
      }).toList();
    } catch (error) {
      print(error);
    }
    return null;
  }

  @override
  Future<List<SaleModel>?> getReturnSalesInvoice(int invoiceNumber) async {
    try {
      final value = await database.rawQuery(
          'select * from returnSales where saleInvoice = $invoiceNumber');

      return value.map<SaleModel>((element) {
        return SaleModel.fromJson(element);
      }).toList();
    } catch (error) {
      print(error);
    }
    return null;
  }

  @override
  Future<List<ProductOperationModel>?> getSalesOperations(
    int productId,
  ) async {
    try {
      final value = await database
          .rawQuery('select * from salesNew where productId = \'$productId\'');
      List<ProductOperationModel> productOperation = [];
      for (int i = 0; i < value.length; i++) {
        String date = await SalesUseCases.getSaleDateUseCase(
          int.parse(
            value[i]['saleInvoice'].toString(),
          ),
        );
        if (productOperation.isNotEmpty &&
            productOperation.last.date == date.substring(0, 10)) {
          productOperation.last.quantity +=
              double.parse(value[i]['quantity'].toString());

        } else {
          productOperation.add(ProductOperationModel(
            name: value[i]['productName'].toString(),
            price: double.parse(value[i]['price'].toString()) /
                double.parse(value[i]['quantity'].toString()),
            quantity: double.parse(value[i]['quantity'].toString()),
            operationType: 'sell',
            date: date.substring(0, 10),
          )
          );

        }
      }
      return productOperation;
    } catch (error) {
      print(error);
    }
    return null;
  }
}
