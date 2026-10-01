
import 'package:market/features/employers/domain/repositories/employers_repositories.dart';

import '../../../sales/data/models/sale_model.dart';

class GetInvoicesEmployerUseCase{
  late final  EmployersRepositories repositories;

  GetInvoicesEmployerUseCase(this.repositories);

  // the call function will execute when use object of the class
  Future<
  (
  List<InvoiceModel>? invoices,
  List<InvoiceModel>? todayInvoices,
  List<String>? dates
  )?>call( String userName) async{
    return await repositories.getInvoices(userName);
  }
}