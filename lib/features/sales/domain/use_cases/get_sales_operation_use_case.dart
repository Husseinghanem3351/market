import 'package:market/features/products/data/models/product_operation_model.dart';
import 'package:market/features/sales/domain/repositories/sales_repositories.dart';

class GetSalesOperationUseCase {
  late final SalesRepositories repositories;

  GetSalesOperationUseCase(this.repositories);

  // the call function will execute when use object of the class
  Future<List<ProductOperationModel>?> call(int productId) async {
    return await repositories.getSalesOperations(productId);
  }
}
