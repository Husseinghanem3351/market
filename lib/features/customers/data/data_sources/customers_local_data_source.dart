import 'package:flutter/foundation.dart';
import 'package:market/features/customers/data/models/payments_customer_model.dart';
import 'package:market/features/sales/data/data_sources/invoices_local_data_source.dart';
import 'package:market/features/sales/data/models/sale_model.dart';
import 'package:market/global/database.dart';
import 'package:market/global/existing_amount.dart';
import 'package:market/global/global_methods.dart';
import '../models/customer_model.dart';

abstract class CustomersLocalDataSource {
  Future<int?> addCustomer(CustomerModel customer);

  Future<void> deleteCustomer(int id);

  Future<void> deletePayCustomer(
    PaymentsCustomerModel payment,
    CustomerModel customer,
  );

  Future<void> updateCustomer(CustomerModel customer);

  Future<void> resetCustomerAccount(CustomerModel customer);

  Future<List<CustomerModel>?> getCustomers();

  Future<CustomerModel?> getCustomer(int customerId);

  Future<void> payDept(double deptAmount, CustomerModel customer);

  Future<List<PaymentsCustomerModel>?> getPayingCustomer(int customerId);

  Future<List<PaymentsCustomerModel>> getArchivedPayingCustomer(int customerId);

  Future<List<InvoiceModel>> getArchivedCustomerInvoices(int customerId);
}

class CustomersLocalDataSourceImplementation
    implements CustomersLocalDataSource {
  @override
  Future<int?> addCustomer(CustomerModel customer) async {
    try {
      return await database.transaction(
        (txn) => txn.insert(
          'customers',
          customer.toJson(),
        ),
      );
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
    return null;
  }

  @override
  Future<void> deleteCustomer(int id) async {
    try {
      await database.rawDelete('delete from customers where id=$id');
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
  }

  @override
  Future<List<CustomerModel>?> getCustomers() async {
    try {
      final value = await database.rawQuery('select * from customers');
      return value
          .map<CustomerModel>((e) => CustomerModel.fromJson(e))
          .toList();
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
    return null;
  }

  @override
  Future<void> updateCustomer(CustomerModel customer) async {
    try {
      await database.rawUpdate('update customers set '
          'name=\'${customer.name}\','
          'isAdmin=\'${customer.isAdmin}\','
          'deptAmount=${customer.deptAmount} '
          'where id=${customer.id}');
    } catch (error) {
      print(error);
    }
  }

  @override
  Future<void> payDept(
    double deptAmount,
    CustomerModel customer,
  ) async {
    try {
      InvoicesLocalDataSource invoicesLocalDataSource =
          InvoiceLocalDataSourceImplementation();
      await database.insert('customerPaying', {
        'date': DateTime.now().toString().substring(0, 10),
        'amount': deptAmount,
        'customerId': customer.id,
      });
      addExistingAmount(deptAmount);
      List<InvoiceModel>? invoices =
          await invoicesLocalDataSource.getCustomerInvoice(customer.id!);

      double newDept = (customer.deptAmount ?? 0);
      double sumInvoices = 0;
      double reward = 0;
      int index = 0;
      while (index < invoices!.length) {
        if (sumInvoices < newDept) {
          sumInvoices += invoices[index].price;
        } else {
          if (invoices[index].status == 'not paid') {
            invoices[index].status = 'paid';
            await invoicesLocalDataSource.updateInvoice(invoices[index]);
            reward += invoices[index].reward;
          }
        }
        index++;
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

      double allRewards =
          (rewardAmount.isNotEmpty && rewardAmount[0]['reward'] != null)
              ? double.tryParse(rewardAmount[0]['reward'].toString()) ?? 0
              : 0;
      await database.rawUpdate(
        'update reward set sales= ${allSales + deptAmount} where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
      );
      await database.rawUpdate(
        'update reward set reward= ${allRewards + reward} where dateAndTime =\'${DateTime.now().toString().substring(0, 10)}\'',
      );
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
  }

  @override
  Future<List<PaymentsCustomerModel>?> getPayingCustomer(int customerId) async {
    try {
      final value = await database.rawQuery(
        'select * from customerPaying where customerId = $customerId',
      );
      return value
          .map(
            (e) => PaymentsCustomerModel.fromJson(e),
          )
          .toList();
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
    }
    return null;
  }

  @override
  Future<void> resetCustomerAccount(CustomerModel customer) async {
    await database.transaction((txn) async {
      await txn.execute(
          'CREATE TABLE IF NOT EXISTS archivedCustomerPaying AS SELECT * FROM customerPaying WHERE 0');
      await txn.rawInsert(
          'INSERT INTO archivedCustomerPaying SELECT * FROM customerPaying WHERE customerId = ? AND id NOT IN (SELECT id FROM archivedCustomerPaying)',
          [customer.id]);

      await txn.rawDelete(
          'DELETE FROM customerPaying WHERE customerId = ?', [customer.id]);
    });
  }

  @override
  Future<List<PaymentsCustomerModel>> getArchivedPayingCustomer(
      int customerId) async {
    final tables = await database.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'archivedCustomerPaying'");
    if (tables.isEmpty) return [];
    final rows = await database.rawQuery(
        'SELECT * FROM archivedCustomerPaying WHERE customerId = ? ORDER BY date DESC, id DESC',
        [customerId]);
    return rows.map((row) => PaymentsCustomerModel.fromJson(row)).toList();
  }

  @override
  Future<List<InvoiceModel>> getArchivedCustomerInvoices(int customerId) async {
    final rows = await database.rawQuery(
        "SELECT * FROM salesInvoicesNew WHERE customerId = ? AND status = 'paid' ORDER BY dateAndTime DESC",
        [customerId]);
    final invoices = <InvoiceModel>[];
    for (final row in rows) {
      final invoice = InvoiceModel.fromJson(Map<String, dynamic>.from(row));
      final sales = await database.rawQuery(
          'SELECT * FROM salesNew WHERE saleInvoice = ?', [invoice.id]);
      invoice.sales = sales
          .map((sale) => SaleModel.fromJson(Map<String, dynamic>.from(sale)))
          .toList();
      invoices.add(invoice);
    }
    return invoices;
  }

  @override
  Future<CustomerModel?> getCustomer(int customerId) async {
    try {
      final value = await database
          .rawQuery('select * from customers where id = $customerId');
      return CustomerModel.fromJson(value[0]);
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
    return null;
  }

  @override
  Future<void> deletePayCustomer(
    PaymentsCustomerModel payment,
    CustomerModel customer,
  ) async {
    InvoicesLocalDataSource invoicesLocalDataSource =
        InvoiceLocalDataSourceImplementation();

    await database.rawDelete(
      'delete from customerPaying where id = ${payment.id}',
    );
    List<InvoiceModel>? invoices =
        await invoicesLocalDataSource.getCustomerInvoice(customer.id!);
    double paying = payment.payAmount;
    double sumInvoices = 0;
    double reward = 0;
    int index = invoices!.length - 1;
    while (index >= 0) {
      if (sumInvoices < paying &&
          DateTime.parse(payment.date)
              .isAfter(DateTime.parse(invoices[index].dateAndTime))) {
        sumInvoices += invoices[index].price;
        invoices[index].status = 'not paid';
        await invoicesLocalDataSource.updateInvoice(invoices[index]);
        reward += invoices[index].reward;
      } else {
        break;
      }
      index--;
    }
    var value = await database.rawQuery(
      'select * from reward where dateAndTime =\'${payment.date}\'',
    );
    double allSales = double.tryParse(value[0]['sales'].toString()) ?? 0;

    double allRewards = double.tryParse(value[0]['reward'].toString()) ?? 0;

    database.rawUpdate(
      'update reward set sales= ${allSales - (payment.payAmount)} where dateAndTime =\'${payment.date}\'',
    );

    database.rawUpdate(
      'update reward set reward= ${allRewards - reward} where dateAndTime =\'${payment.date}\'',
    );
  }
}
