
import 'package:market/features/employers/domain/repositories/employers_repositories.dart';

import '../../../sales/data/models/sale_model.dart';

class GetDayInvoicesEmployerUseCase{
  late final  EmployersRepositories repositories;

  GetDayInvoicesEmployerUseCase(this.repositories);

  // the call function will execute when use object of the class
  Future<List<InvoiceModel>> call(String date, String userName) async{
    return await repositories.getDayInvoices(date, userName);
  }
}