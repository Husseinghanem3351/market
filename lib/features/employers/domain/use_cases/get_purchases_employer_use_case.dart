
import 'package:market/features/employers/domain/repositories/employers_repositories.dart';
import 'package:market/features/purchase/data/models/purchase_model.dart';

class GetPurchasesEmployerUseCase{
  late final  EmployersRepositories repositories;

  GetPurchasesEmployerUseCase(this.repositories);

  // the call function will execute when use object of the class
  Future<List<PurchaseModel>?> call( String userName) async{
    return await repositories.getPurchases( userName);
  }
}