import 'package:market/features/customers/data/models/customer_model.dart';
import 'package:market/features/customers/domain/repositories/customers_repositories.dart';

class GetCustomerUseCase{
  late final  CustomersRepositories repositories;

  GetCustomerUseCase(this.repositories);

  // the call function will execute when use object of the class
  Future<CustomerModel?> call(int customerId) async{
    return await repositories.getCustomer(customerId);
  }
}