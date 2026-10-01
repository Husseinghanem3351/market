
import 'package:market/features/employers/domain/repositories/employers_repositories.dart';
import 'package:market/features/purchase/data/models/purchase_model.dart';


class GetDayPurchasesEmployerUseCase{
  late final  EmployersRepositories repositories;

  GetDayPurchasesEmployerUseCase(this.repositories);

  // the call function will execute when use object of the class
  Future<List<PurchaseModel>?> call(String date, String userName) async{
    return await repositories.getDayPurchases(date, userName);
  }
}