import 'package:market/features/employers/data/data_sources/employers_local_data_source.dart';
import 'package:market/features/employers/data/models/employer_model.dart';
import 'package:market/features/employers/domain/repositories/employers_repositories.dart';
import 'package:market/features/purchase/data/models/purchase_model.dart';
import 'package:market/features/sales/data/models/sale_model.dart';

class EmployersRepositoriesImplementation implements EmployersRepositories {
  final EmployersLocalDataSource employersLocalDataSource =
      EmployersLocalDataSourceImplementation();

  @override
  Future<void> addEmployer(EmployerModel employerModel) async {
    await employersLocalDataSource.addEmployer(employerModel);
  }

  @override
  Future<void> deleteEmployer(int id) async {
    await employersLocalDataSource.deleteEmployer(id);
  }

  @override
  Future<List<EmployerModel>?> getEmployers() async {
    return await employersLocalDataSource.getEmployers();
  }

  @override
  Future<void> updateEmployer(EmployerModel employerModel) async {
    await employersLocalDataSource.updateEmployer(employerModel);
  }

  @override
  Future<List<InvoiceModel>> getDayInvoices(String date, String userName)async {
    return await employersLocalDataSource.getDayInvoices(date, userName);
  }

  @override
  Future<List<PurchaseModel>?> getDayPurchases(String date, String userName)async {
    return await employersLocalDataSource.getDayPurchases(date, userName);
  }
  @override
  Future<(List<InvoiceModel>?, List<InvoiceModel>?, List<String>?)?> getInvoices(String userName) async{
    return await employersLocalDataSource.getInvoices(userName);
  }

  @override
  Future<List<PurchaseModel>?> getPurchases(String userName)async {
    return await employersLocalDataSource.getPurchases(userName);
  }
}
