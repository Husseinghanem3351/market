
import '../../../purchase/data/models/purchase_model.dart';
import '../../../sales/data/models/sale_model.dart';
import '../../data/models/employer_model.dart';

abstract class EmployersRepositories {
  Future<void> deleteEmployer(int id);
  Future<void> addEmployer(EmployerModel customerModel);
  Future<void> updateEmployer(EmployerModel customerModel);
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