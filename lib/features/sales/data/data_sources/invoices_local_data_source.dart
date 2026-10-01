import 'package:flutter/foundation.dart';
import 'package:market/core/di/injection_container.dart';
import 'package:market/features/customers/data/data_sources/customers_local_data_source.dart';
import 'package:market/features/customers/data/models/customer_model.dart';
import 'package:market/features/products/data/data_sources/products_local_data_source.dart';
import 'package:market/features/sales/data/data_sources/sales_local_data_sources.dart';
import 'package:market/features/sales/data/models/sale_model.dart';
import 'package:market/features/sales/presentation/screens/day_invoices_screen.dart';
import 'package:market/features/sales/presentation/screens/invoices.dart';
import 'package:market/global/existing_amount.dart';
import 'package:market/global/global_methods.dart';
import '../../../../global/database.dart';
import '../../../products/data/models/product_model.dart';

// we need to get invoices and after this we will get sales for each one

abstract class InvoicesLocalDataSource {
  Future<void> addInvoice(InvoiceModel invoice);

  Future<(List<InvoiceModel>?, List<InvoiceModel>?, List<String>?)?>
      getInvoices();

  Future<void> deleteInvoice(InvoiceModel invoice, double price);

  Future<List<InvoiceModel>> getDayInvoices(String date);

  Future<String> getDateSale(int invoiceNumber);

  Future<void> updateInvoice(InvoiceModel invoice);

  Future<void> addReturnInvoice(InvoiceModel invoice);

  Future<List<InvoiceModel>> getReturnInvoice();

  Future<List<InvoiceModel>?> getCustomerInvoice(int customerId);

  Future<void> updateCustomerPrices(int customerId);
}

class InvoiceLocalDataSourceImplementation implements InvoicesLocalDataSource {
  SalesLocalDataSources salesLocalDataSources =
      SalesLocalDataSourceImplementation();
  ProductsLocalDataSource productsLocalDataSource =
      ProductsLocalDataSourceImplementation();
  List<SaleModel>? sales = [];

  @override
  Future<void> addInvoice(InvoiceModel invoice) async {
    try {
      sales = List.from(invoice.sales as Iterable);
      int saleInvoiceId = await database.transaction(
        (txn) => txn.insert(
          'salesInvoicesNew',
          invoice.toJson(),
        ),
      );
      for (var element in sales!) {
        element.saleInvoice = saleInvoiceId;
        salesLocalDataSources.addSale(element, false);
      }
      if (invoice.customerName == null) {
        var salesAmount = await database.rawQuery(
          'select sales from reward where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
        );
        if (salesAmount.isEmpty) {
          await storeAndGetReward();
          salesAmount = await database.rawQuery(
            'select sales from reward where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
          );
        }
        var rewardAmount = await database.rawQuery(
          'select reward from reward where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
        );
        double allSales =
            double.tryParse(salesAmount[0]['sales'].toString()) ?? 0;
        double allRewards =
            double.tryParse(rewardAmount[0]['reward'].toString()) ?? 0;
        database.rawUpdate(
          'update reward set sales= ${allSales + invoice.price} where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
        );
        addExistingAmount(invoice.price);
        database.rawUpdate(
          'update reward set reward= ${allRewards + invoice.reward} where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
        );
      }
      // sales?.clear();
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
  }

  @override
  Future<void> deleteInvoice(InvoiceModel invoice, double price) async {
    try {
      if (invoice.sales != null) {
        salesLocalDataSources.deleteInvoiceSales(invoice.id!);
      }
      await database.rawDelete(
        'delete from salesInvoicesNew where id =${invoice.id}',
      );

      if (invoice.customerId == null) {
        var value = await database.rawQuery(
          'select sales from reward where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
        );
        if (value.isEmpty) {
          await storeAndGetReward();
          value = await database.rawQuery(
            'select sales from reward where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
          );
        }
        var rewardAmount = await database.rawQuery(
          'select reward from reward where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
        );
        double allSales = (value.isNotEmpty && value[0]['sales'] != null)
            ? double.tryParse(value[0]['sales'].toString()) ?? 0
            : 0;

        double allRewards = (rewardAmount.isNotEmpty && rewardAmount[0]['reward'] != null)
            ? double.tryParse(rewardAmount[0]['reward'].toString()) ?? 0
            : 0;
        await database.rawUpdate(
          'update reward set sales= ${allSales - price} where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
        );
        minExistingAmount(price);
        await database.rawUpdate(
          'update reward set reward= ${allRewards - invoice.reward} where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
        );
      }
      else{
        CustomersLocalDataSource customersLocalDataSource = sl<CustomersLocalDataSource>();
        CustomerModel? customer = await customersLocalDataSource.getCustomer(invoice.customerId!);
        if(customer!=null) {
          customer.deptAmount = (customer.deptAmount ?? 0) - price;
          await customersLocalDataSource.updateCustomer(customer);
        }
      }
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
  }

  @override
  Future<
      (
        List<InvoiceModel>? invoices,
        List<InvoiceModel>? todayInvoices,
        List<String>? dates
      )?> getInvoices() async {
    try {
      final allInvoices = await database.rawQuery(
        'select * from salesInvoicesNew order by dateAndTime desc',
      );
      final todayInvoices = await database.rawQuery(
        'select * from salesInvoicesNew where dateAndTime like\'${DateTime.now().toString().substring(0, 10)}%\' order by dateAndTime desc',
      );
      final dates = await database.rawQuery(
        'select dateAndTime from salesInvoicesNew order by dateAndTime desc',
      );

      var invoices = allInvoices.map<InvoiceModel>((e) {
        InvoiceModel invoiceModel = InvoiceModel.fromJson(e);
        return invoiceModel;
      }).toList();
      List<InvoiceModel> todayInvoicesVar = [];
      for (var element in todayInvoices) {
        InvoiceModel invoiceModel = InvoiceModel.fromJson(element);
        invoiceModel.sales =
            await salesLocalDataSources.getSalesInvoice(invoiceModel.id!);
        todayInvoicesVar.add(invoiceModel);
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
      var allAmounts = await database.rawQuery(
        'select sales,reward from reward where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
      );
      Invoices.total = double.tryParse(allAmounts[0]['sales'].toString()) ?? 0;
      Invoices.reward =
          double.tryParse(allAmounts[0]['reward'].toString()) ?? 0;
      return (invoices, todayInvoicesVar, datesVar);
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
    return null;
    // List<SaleModel> sales=await salesLocalDataSources.getSalesInvoice(id);
  }

  @override
  Future<void> updateInvoice(InvoiceModel invoice) async {
    try {
      database.rawUpdate('update salesInvoicesNew set '
          'price=${invoice.price},'
          'customerId=${invoice.customerId},'
          'status=\'${invoice.status}\','
          'customerName= \'${invoice.customerName}\' '
          'where id=${invoice.id}');
      var sales =
          await salesLocalDataSources.getSalesInvoice(invoice.id!) ?? [];
      for (SaleModel saleItem in sales) {
        await salesLocalDataSources.updateSale(saleItem);
      }
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
  }

  @override
  Future<List<InvoiceModel>> getDayInvoices(String date) async {
    final value = await database.rawQuery(
        'select * from salesInvoicesNew where dateAndTime like \'$date%\' order by dateAndTime desc');

    List<InvoiceModel> dayInvoices = [];
    for (var element in value) {
      InvoiceModel invoiceModel = InvoiceModel.fromJson(element);
      invoiceModel.sales =
          await salesLocalDataSources.getSalesInvoice(invoiceModel.id!);
      dayInvoices.add(invoiceModel);
    }
    var allAmounts = await database.rawQuery(
      'select sales,reward from reward where dateAndTime =\'$date\'',
    );

    double reward = double.tryParse(
            (allAmounts.isNotEmpty ? allAmounts[0]['reward'] ?? 0 : 0)
                .toString()) ??
        0;
    double total = double.tryParse(
            (allAmounts.isNotEmpty ? allAmounts[0]['sales'] ?? 0 : 0)
                .toString()) ??
        0;
    DayInvoicesScreen.reward = reward;
    DayInvoicesScreen.total = total;

    return dayInvoices;
  }

  @override
  Future<String> getDateSale(int invoiceNumber) async {
    final value = await database.rawQuery(
        'select * from salesInvoicesNew where id = \'$invoiceNumber\'');
    if (value.isEmpty) {
      await database.rawDelete(
        'delete from salesNew where saleInvoice = $invoiceNumber',
      );
      return DateTime.now().toString();
    }
    return value[0]['dateAndTime'].toString();
  }

  @override
  Future<void> addReturnInvoice(InvoiceModel invoice) async {
    sales = List.from(invoice.sales as Iterable);
    double reward = 0;
    int saleInvoiceId = await database.transaction(
      (txn) => txn.insert(
        'returnSalesInvoice',
        invoice.toJson(),
      ),
    );
    for (var element in sales!) {
      element.saleInvoice = saleInvoiceId;
      salesLocalDataSources.addSale(element, true);
      reward += (element.price - (element.buyingPrice! * element.quantity));
    }
    var value = await database.rawQuery(
      'select sales from reward where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
    );
    if (value.isEmpty) {
      await storeAndGetReward();
      value = await database.rawQuery(
        'select sales from reward where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
      );
    }
    var rewardAmount = await database.rawQuery(
      'select reward from reward where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
    );
    double allSales = (value.isNotEmpty && value[0]['sales'] != null)
        ? double.tryParse(value[0]['sales'].toString()) ?? 0
        : 0;

    double allRewards = (rewardAmount.isNotEmpty && rewardAmount[0]['reward'] != null)
        ? double.tryParse(rewardAmount[0]['reward'].toString()) ?? 0
        : 0;
    await database.rawUpdate(
      'update reward set sales= ${allSales - invoice.price} where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
    );
    minExistingAmount(invoice.price);
    await database.rawUpdate(
      'update reward set reward= ${allRewards - reward} where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
    );
    sales?.clear();
  }

  @override
  Future<List<InvoiceModel>> getReturnInvoice() async {
    final allInvoices = await database
        .rawQuery('select * from returnSalesInvoice order by dateAndTime desc');
    List<InvoiceModel> invoices = [];

    for (var element in allInvoices) {
      InvoiceModel invoiceModel = InvoiceModel.fromJson(element);
      invoiceModel.sales =
          await salesLocalDataSources.getReturnSalesInvoice(invoiceModel.id!);
      if (invoiceModel.dateAndTime.toString().substring(0, 10) ==
          DateTime.now().toString().substring(0, 10)) {
        for (var element in invoiceModel.sales!) {
          ProductModel? product =
              await productsLocalDataSource.searchProductId(element.productId);

          Invoices.reward -=
              element.price - (element.quantity * product!.buyingPrice);
        }
      }
      invoices.add(invoiceModel);
    }
    return invoices;
  }

  @override
  Future<List<InvoiceModel>?> getCustomerInvoice(int customerId) async {
    try {
      List<InvoiceModel> invoices = [];
      final invoicesValue = await database.rawQuery(
          'select * from salesInvoicesNew where customerId= $customerId order by dateAndTime desc');
      for (var element in invoicesValue) {
        InvoiceModel invoiceModel = InvoiceModel.fromJson(element);
        invoiceModel.sales =
            await salesLocalDataSources.getSalesInvoice(invoiceModel.id!);
        invoices.add(invoiceModel);
      }
      return invoices;
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
    return null;
  }

  @override
  Future<void> updateCustomerPrices(int customerId) async {
    database
        .rawQuery(
            'select * from salesInvoicesNew where customerId= $customerId order by dateAndTime desc')
        .then(
      (value) async {
        var dept = await database.rawQuery(
          'select deptAmount from customers where id = $customerId',
        );
        double deptAmount = dept[0]['deptAmount'] as double;
        for (var element in value) {
          InvoiceModel invoice = InvoiceModel.fromJson(element);
          invoice.sales =
              await salesLocalDataSources.getSalesInvoice(invoice.id!);

          if (invoice.status == 'not paid') {
            double newInvoicePrice = 0;
            for (var element in invoice.sales!) {
              ProductModel? productModel = await productsLocalDataSource
                  .searchProductId(element.productId);
              double price= (productModel?.sellingPrice??element.piecePrice * element.quantity)
                  .toDouble();
              price += (500 - (price % 500) == 500)
                  ? 0
                  : 500 - (price % 500);
              element.price=price;
              salesLocalDataSources.updateSale(element);
              newInvoicePrice += element.price;
            }
            if (newInvoicePrice != invoice.price) {
              deptAmount += newInvoicePrice - invoice.price;
              invoice.price = newInvoicePrice;
              updateInvoice(invoice);
              await database.rawUpdate('update customers set '
                  'deptAmount = $deptAmount '
                  'where id = $customerId');
            }
          }
        }
      },
    );
  }
}
