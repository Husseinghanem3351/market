import 'package:market/features/customers/data/models/customer_model.dart';

abstract class CustomersRepositories {
  Future<void> deleteCustomer(int id);
  Future<int?> addCustomer(CustomerModel customerModel);
  Future<void> updateCustomer(CustomerModel customerModel);
  Future<void> resetAccount(CustomerModel customerModel);
  Future<List<CustomerModel>?> getCustomers();
  Future<CustomerModel?> getCustomer(int customerId);

}