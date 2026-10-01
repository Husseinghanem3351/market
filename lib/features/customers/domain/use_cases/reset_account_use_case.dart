import 'package:market/features/customers/data/models/customer_model.dart';
import 'package:market/features/customers/domain/repositories/customers_repositories.dart';

class ResetAccountUseCase{
  late final  CustomersRepositories repositories;

  ResetAccountUseCase(this.repositories);

  // the call function will execute when use object of the class
  Future<void> call(CustomerModel customerModel) async{
    return await repositories.resetAccount(customerModel);
  }
}