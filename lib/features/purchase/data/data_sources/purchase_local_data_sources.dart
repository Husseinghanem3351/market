import 'package:flutter/material.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/products/data/models/product_operation_model.dart';
import 'package:market/features/purchase/data/models/company_model.dart';
import 'package:market/features/purchase/data/models/purchase_model.dart';
import 'package:market/global/database.dart';
import 'package:market/global/existing_amount.dart';
import 'package:market/global/global_methods.dart';
import 'package:market/global/use_cases.dart';

import '../../../../global/global.dart';
import '../../../../global/widgets/show_toast.dart';

// each sale has one product invoice number
// each invoice has just id and dateTime
// so we get invoices, and then for each invoice we will get products

abstract class PurchaseLocalDataSources {
  Future<void> addPurchase(
    PurchaseModel purchaseModel, {
    int? purchaseInvoiceId,
  });

  Future<List<PurchaseModel>?> getPurchases();

  Future<void> deleteCompany(int id);
  Future<void> deleteCompanyInvoices(int id);

  Future<List<PurchaseModel>?> getDayPurchases(String date);

  Future<List<ProductOperationModel>?> getPurchasesOperations(int productId);

  Future<List<PurchaseModel>?> getProductPurchases(int productId);

  Future<void> deletePurchase(PurchaseModel purchaseModel);

  Future<void> updatePurchase(PurchaseModel purchaseModel);

  Future<bool> checkBarcode(String barcode, BuildContext context);

  Future<bool> checkName(String name, BuildContext context);

  Future<void> addPurchasesInvoice({
    required String note,
    required double price,
    required int? companyId,
    required double? payingAmount,
    required List<PurchaseModel> purchases,
  });

  Future<void> addNewCompany(String name);

  Future<void> addAmountToCompany(CompanyModel company, double amount);

  Future<List<CompanyModel>> getCompanies();

  Future<List<PurchasesInvoice>> getCompanyInvoices(int companyId);
}

class PurchaseLocalDataSourceImplementation
    implements PurchaseLocalDataSources {
  @override
  Future<void> addPurchasesInvoice({
    required String note,
    required double price,
    required int? companyId,
    required double? payingAmount,
    required List<PurchaseModel> purchases,
  }) async {
    try {
      List<PurchaseModel> purchasesList=List.from(purchases as Iterable);
      int id = await database.transaction((txn) => txn.insert(
            'purchaseInvoices',
            {
              'companyId': companyId,
              'dateAndTime': DateTime.now().toString(),
              'userName': currentUserName,
              'note': note,
              'price': price,
              'payingAmount': payingAmount ?? 0,
            },
          ));
      if (companyId != null) {
        final companyValue = await database
            .rawQuery('select * from companies where id = ?', [companyId]);
        if (companyValue.isNotEmpty) {
          CompanyModel company = CompanyModel.fromJson(companyValue[0]);
          double newAmount = splitFun( company.deptAmount + price - (payingAmount ?? 0));
          await database.rawUpdate('update companies set amount = ? where id = ?', [newAmount, companyId]);
        }
      }
      minExistingAmount(payingAmount??0);
      for (final element in purchasesList) {
         await addPurchase(
          element,
          purchaseInvoiceId: id,
        );
      }
    } catch (e) {
      print(e);
    }
  }

  @override
  Future<void> addPurchase(
    PurchaseModel purchaseModel, {
    int? purchaseInvoiceId,
  }) async {
    if (purchaseModel.productId != null) {
      final ProductModel product =
          await ProductsUseCases.searchProductIdUseCase(
              purchaseModel.productId!);
      database.delete('barcodes',
          where: 'productId=${purchaseModel.productId}');
      for (var element in purchaseModel.barcodes!) {
        await database.transaction((txn) => txn.insert(
              'barcodes',
              {
                'productId': purchaseModel.productId,
                'barcode': element,
              },
            ));
      }
      updateProduct(
        purchaseModel,
        product,
      );
    } else {
      ProductModel product = ProductModel(
        name: purchaseModel.productName,
        quantity: purchaseModel.quantity,
        buyingPrice: purchaseModel.buyingPrice,
        sellingPrice: purchaseModel.sellingPrice,
        dollarPrice: purchaseModel.dollarPrice,
        packageQuantity: purchaseModel.package,
        packagePrice: purchaseModel.packagePrice,
        buyingDollarPrice: purchaseModel.buyingDollarPrice,
        barcodes: purchaseModel.barcodes,
      );
      final id = await database.transaction(
        (txn) => txn.insert(
          'productsNew',
          product.toJson(),
        ),
      );

      for (var element in product.barcodes!) {
        await database.transaction((txn) => txn.insert(
              'barcodes',
              {
                'productId': id,
                'barcode': element,
              },
            ));
      }

      purchaseModel.productId = id;
    }
    var value = await database.rawQuery(
      'select purchases from reward where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
    );
    double allPurchase = 0;
    if (value.isNotEmpty) {
      allPurchase = double.parse(value[0]['purchases'].toString());
    }
    double price=purchaseModel.buyingPrice * purchaseModel.quantity;
    database.rawUpdate(
      'update reward set purchases= ${allPurchase + (price)} where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
    );
    purchaseModel.purchaseInvoice=purchaseInvoiceId;
    await database.transaction(
      (txn) => txn.insert(
        'purchaseNew',
        purchaseModel.toJson(),
      ),
    );
    if(purchaseModel.purchaseInvoice==null){
      minExistingAmount(price);
    }
  }

  @override
  Future<void> deleteCompany(int id) async {
    database.delete('companies', where: 'id=$id');
  }

  @override
  Future<void> deletePurchase(
    PurchaseModel purchaseModel,
  ) async {
    try {
      database.rawDelete(
        'delete from purchaseNew where id =${purchaseModel.id}',
      );

      database.rawUpdate('update productsNew set '
          'quantity = quantity - ${purchaseModel.quantity} '
          'where id = \'${purchaseModel.productId}\'');
      var value = await database.rawQuery(
        'select purchases from reward where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
      );
      double allPurchase = 0;
      if (value.isNotEmpty) {
        allPurchase = double.parse(value[0]['purchases'].toString());
      }
      double price=purchaseModel.buyingPrice * purchaseModel.quantity;
      database.rawUpdate(
        'update reward set purchases= ${allPurchase - (price)} where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
      );
      addExistingAmount(price);
    } catch (error) {
      print(error);
    }
  }

  @override
  Future<List<PurchaseModel>?> getPurchases() async {
    try {
      final value = await database
          .rawQuery('select * from purchaseNew order by dateAndTime desc');
      // await database.rawQuery('delete from salesNew where id>0');
      // value.forEach((element) {
      //   PurchaseModel purchaseModel=PurchaseModel.fromJson(element);
      //   database.insert('purchaseNew', purchaseModel.toJson());
      // },);
      return value
          .map<PurchaseModel>((e) => PurchaseModel.fromJson(e))
          .toList();
    } catch (error) {
      print(error);
    }
    return null;
  }

  @override
  Future<List<PurchaseModel>?> getProductPurchases(int productId) async {
    try {
      final value = await database.rawQuery(
          'select * from purchaseNew where productId = \'$productId\' order by dateAndTime desc');
      return value
          .map<PurchaseModel>((e) => PurchaseModel.fromJson(e))
          .toList();
    } catch (error) {
      print(error);
    }
    return null;
  }

  @override
  Future<void> updatePurchase(PurchaseModel purchaseModel) async {
    try {
      database.rawUpdate('update purchaseNew set '
          'quantity=${purchaseModel.quantity},'
          'buyingPrice=${purchaseModel.buyingPrice}'
          'sellingPrice=${purchaseModel.sellingPrice}'
          'productId=${purchaseModel.productId}'
          'where id=${purchaseModel.id}');
    } catch (error) {
      print(error);
    }
  }

  @override
  Future<List<ProductOperationModel>?> getPurchasesOperations(
      int productId) async {
    final value = await database.rawQuery(
        'select * from purchaseNew where productId = \'$productId\' order by dateAndTime desc');

    return value.map<ProductOperationModel>((e) {
      return ProductOperationModel(
        name: e['productName'].toString(),
        quantity: parseDouble(e['quantity']),
        price: parseDouble(e['buyingPrice']),
        date: e['dateAndTime'].toString(),
        operationType: 'purchase',
      );
    }).toList();
  }

  @override
  Future<List<PurchaseModel>?> getDayPurchases(String date) async {
    final value = await database.rawQuery(
        'select * from purchaseNew where dateAndTime like \'$date%\' order by dateAndTime desc');
    return value.map<PurchaseModel>((e) => PurchaseModel.fromJson(e)).toList();
  }

  @override
  Future<bool> checkBarcode(String barcode, BuildContext context) async {
    final value = await database
        .rawQuery('select * from barcodes where barcode = ?', [barcode]);
    if (value.isNotEmpty) {
      if (context.mounted) {
        showToast(
            context: context,
            msg: 'هناك خطأ تحقق اذا كان الباركود موجود مسبقا',
            color: Colors.red);
      }
      return false;
    }
    return true;
  }

  @override
  Future<bool> checkName(String name, BuildContext context) async {
    final value = await database
        .rawQuery('select * from productsNew where name = ?', [name]);
    if (value.isNotEmpty) {
      if (context.mounted) {
        showToast(
            context: context,
            msg: 'هناك خطأ تحقق اذا كان الاسم موجود مسبقا',
            color: Colors.red);
      }
      return false;
    }
    return true;
  }

  void updateProduct(
    PurchaseModel purchaseModel,
    ProductModel product,
  ) {
    double buyingPrice = (purchaseModel.quantity + product.quantity==0)?purchaseModel.buyingPrice: ((purchaseModel.buyingPrice * purchaseModel.quantity) +
            (product.quantity * product.buyingPrice)) /
        (purchaseModel.quantity + product.quantity);
    database.transaction((txn) async {
      database.rawUpdate('update productsNew set '
          'quantity=${splitFun(purchaseModel.quantity + product.quantity)},'
          'categoryId=${purchaseModel.categoryId},'
          'buyingPrice=${splitFun(buyingPrice)},'
          'sellingPrice=${purchaseModel.sellingPrice},'
          'dollarPrice=${purchaseModel.dollarPrice ?? product.dollarPrice},'
          'packageQuantity=${purchaseModel.package ?? product.packageQuantity},'
          'buyingPriceDollar=${purchaseModel.buyingDollarPrice ?? product.buyingDollarPrice},'
          'packagePrice=${purchaseModel.packagePrice ?? product.packagePrice} '
          'where id = \'${purchaseModel.productId}\'');
    });
  }

  @override
  Future<void> addNewCompany(String name) async {
    await database.transaction((txn) => txn.insert(
          'companies',
          {
            'companyName': name,
            'amount': 0,
          },
        ));
  }

  @override
  Future<List<CompanyModel>> getCompanies() async {
    final companiesValue = await database.query('companies', where: null);
    return companiesValue
        .map(
          (e) => CompanyModel.fromJson(e),
        )
        .toList();
  }

  @override
  Future<List<PurchasesInvoice>> getCompanyInvoices(int companyId) async {
    final companyInvoicesValue = await database.rawQuery('select * from purchaseInvoices where companyId = $companyId');
    List<PurchasesInvoice> purchasesInvoices = [];
    for(int i=0;i<companyInvoicesValue.length;i++) {
      final purchasesVal = await database.rawQuery('select * from purchaseNew where purchaseInvoiceId = ${companyInvoicesValue[i]['id']}');
      List<PurchaseModel> purchases = purchasesVal
          .map(
            (e) => PurchaseModel.fromJson(e),
      )
          .toList();
      purchasesInvoices.add(
        PurchasesInvoice(
          purchases: purchases,
          payingAmount: double.parse(companyInvoicesValue[i]['payingAmount'].toString()),
          price: double.parse(companyInvoicesValue[i]['price'].toString()),
          note: companyInvoicesValue[i]['note'].toString(),
          dateAndTime: companyInvoicesValue[i]['dateAndTime'].toString(),
          userName: companyInvoicesValue[i]['userName'].toString(),
        ),
      );
    }
    return purchasesInvoices;

  }

  @override
  Future<void> addAmountToCompany(CompanyModel company, double amount) async {
    double addedAmount=splitFun(amount + company.deptAmount);
    database.rawUpdate(
        'update companies set amount =$addedAmount where id=${company.id}');
  }

  @override
  Future<void> deleteCompanyInvoices(int id)async {

    database.rawDelete(
      'delete from purchaseInvoices where companyId =$id',
    );
  }
}
