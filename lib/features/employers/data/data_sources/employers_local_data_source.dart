import 'package:market/features/employers/presentation/screens/day_invoices_screen.dart';
import 'package:market/features/employers/presentation/screens/invoices.dart';
import 'package:market/features/products/data/data_sources/products_local_data_source.dart';
import 'package:market/features/sales/data/data_sources/sales_local_data_sources.dart';
import 'package:market/global/database.dart';
import '../../../products/data/models/product_model.dart';
import '../../../purchase/data/models/purchase_model.dart';
import '../../../sales/data/models/sale_model.dart';
import '../models/employer_model.dart';

abstract class EmployersLocalDataSource {
  Future<void> addEmployer(EmployerModel employer);

  Future<void> deleteEmployer(int id);

  Future<void> updateEmployer(EmployerModel employer);

  Future<List<EmployerModel>?> getEmployers();
  Future<List<PurchaseModel>?> getDayPurchases(String date, String userName);
  Future<List<PurchaseModel>?> getPurchases(String userName);
  Future<List<InvoiceModel>> getDayInvoices(
      String date, String userName);
  Future<
      (
      List<InvoiceModel>? invoices,
      List<InvoiceModel>? todayInvoices,
      List<String>? dates
      )?> getInvoices(String userName);
}

class EmployersLocalDataSourceImplementation
    implements EmployersLocalDataSource {
  SalesLocalDataSources salesLocalDataSources =
      SalesLocalDataSourceImplementation();
  ProductsLocalDataSource productsLocalDataSource =
      ProductsLocalDataSourceImplementation();

  @override
  Future<List<PurchaseModel>?> getDayPurchases(String date, String userName) async {
    final value = await database.rawQuery(
        'select * from purchaseNew where  userName = \'$userName\' and dateAndTime like \'$date%\' order by dateAndTime desc');
    return value.map<PurchaseModel>((e) => PurchaseModel.fromJson(e)).toList();
  }

  @override
  Future<List<PurchaseModel>?> getPurchases(String userName) async {
    try {
      final value = await database.rawQuery(
          'select * from purchaseNew where userName = ? order by dateAndTime desc',
          [userName]);
      return value
          .map<PurchaseModel>((e) => PurchaseModel.fromJson(e))
          .toList();
    } catch (error) {
      print(error);
    }
    return null;
  }

  @override
  Future<List<InvoiceModel>> getDayInvoices(
      String date, String userName) async {
    final value = await database.rawQuery(
        'select * from salesInvoicesNew where userName = \'$userName\' dateAndTime like \'$date%\' order by dateAndTime desc');
    final returnInvoices = await database.rawQuery(
        'select * from returnSalesInvoice where userName = \'$userName\' dateAndTime like \'$date%\' order by dateAndTime desc');
    for (var element in returnInvoices) {
      InvoiceModel invoiceModel = InvoiceModel.fromJson(element);
      invoiceModel.sales =
          await salesLocalDataSources.getSalesInvoice(invoiceModel.id!);
      for (var element in invoiceModel.sales!) {
        ProductModel? product =
            await productsLocalDataSource.searchProductId(element.productId);
        if (product != null) {
          DayInvoicesScreen.reward -=
              (product.sellingPrice - product.buyingPrice) * element.quantity;
        }
      }
      DayInvoicesScreen.reward += invoiceModel.discount;
      DayInvoicesScreen.total += invoiceModel.discount;
      DayInvoicesScreen.total -= invoiceModel.price;
    }
    List<InvoiceModel> dayInvoices = [];
    for (var element in value) {
      InvoiceModel invoiceModel = InvoiceModel.fromJson(element);
      dayInvoices.add(invoiceModel);

      invoiceModel.sales =
          await salesLocalDataSources.getSalesInvoice(invoiceModel.id!);

      if(invoiceModel.customerId==null) {
        DayInvoicesScreen.reward -= invoiceModel.discount;
        DayInvoicesScreen.reward += invoiceModel.reward;
        DayInvoicesScreen.total -= invoiceModel.discount;
        DayInvoicesScreen.total += invoiceModel.price;
      }
      final value = await database.rawQuery(
        'select * from customerPaying where userName = $userName',
      );
      for (final element in value) {
        DayInvoicesScreen.total += double.parse(element['amount'].toString());
      }
    }
    return dayInvoices;
  }

  @override
  Future<
      (
        List<InvoiceModel>? invoices,
        List<InvoiceModel>? todayInvoices,
        List<String>? dates
      )?> getInvoices(String userName) async {
    try {
      final allInvoices = await database.rawQuery(
          'select * from salesInvoicesNew where userName = \'$userName\' order by dateAndTime desc');
      final todayInvoices = await database.rawQuery(
          'select * from salesInvoicesNew where userName = \'$userName\' and dateAndTime like\'${DateTime.now().toString().substring(0, 10)}%\' order by dateAndTime desc');
      final dates = await database.rawQuery(
          'select dateAndTime from salesInvoicesNew where userName = \'$userName\' order by dateAndTime desc');
      var invoices = allInvoices.map<InvoiceModel>((e) {
        InvoiceModel invoiceModel = InvoiceModel.fromJson(e);
        return invoiceModel;
      }).toList();
      List<InvoiceModel> todayInvoicesVar = [];
      for (var element in todayInvoices) {
        InvoiceModel invoiceModel = InvoiceModel.fromJson(element);
        todayInvoicesVar.add(invoiceModel);
        invoiceModel.sales =
            await salesLocalDataSources.getSalesInvoice(invoiceModel.id!);

        for (var element in invoiceModel.sales!) {
          ProductModel? product =
              await productsLocalDataSource.searchProductId(element.productId);
          Invoices.reward +=
              (product!.sellingPrice - product.buyingPrice) * element.quantity;
          if ((product.sellingPrice - product.buyingPrice) * element.quantity <
              0) {}
        }
        Invoices.reward -= invoiceModel.discount;
        Invoices.total += invoiceModel.price;
        Invoices.total -= invoiceModel.discount;
      }
      List<String> datesVar = [];
      for (int i = 0; i < dates.length; i++) {
        String date = dates[i]['dateAndTime'].toString();
        date = date.substring(0, 10);
        if (i == 0) {
          datesVar.add(date);
        } else if (datesVar.last != date) {
          datesVar.add(date);
        }
      }
      return (invoices, todayInvoicesVar, datesVar);
    } catch (error) {
      print(error);
    }
    return null;
    // List<SaleModel> sales=await salesLocalDataSources.getSalesInvoice(id);
  }

  @override
  Future<void> addEmployer(EmployerModel employer) async {
    try {
      await database.transaction(
        (txn) => txn.insert(
          'employers',
          employer.toJson(),
        ),
      );
    } catch (error) {
      print(error);
    }
  }

  @override
  Future<void> deleteEmployer(int id) async {
    try {
      await database.rawDelete('delete from employers where id = $id');
    } catch (error) {
      print(error);
    }
  }

  @override
  Future<List<EmployerModel>?> getEmployers() async {
    try {
      final value = await database.rawQuery('select * from employers');
      return value.map<EmployerModel>((e) {
        return EmployerModel.fromJson(e);
      }).toList();
    } catch (error) {
      print(error);
    }
    return null;
  }

  @override
  Future<void> updateEmployer(EmployerModel employer) async {
    try {
      await database.rawUpdate('update employers set '
          'salary= ${employer.salary},'
          'name=\'${employer.name}\','
          'position=\'${employer.position}\','
          'password=\'${employer.password}\','
          'goalAmount= ${employer.goalAmount},'
          'userName=\'${employer.username}\' '
          'where id = ${employer.id}');
    } catch (error) {
      print(error);
    }
  }
}
