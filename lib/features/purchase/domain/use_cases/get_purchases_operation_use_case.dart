import 'package:market/features/products/data/models/product_operation_model.dart';

import '../repositories/purchases_repositories.dart';

class GetPurchasesOperationUseCase {
  late final PurchasesRepositories repositories;

  GetPurchasesOperationUseCase(this.repositories);

  // the call function will execute when use object of the class
  Future<List<ProductOperationModel>?> call(int productId) async {
    return await repositories.getPurchaseOperations(productId);
  }
}
