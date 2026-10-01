
import 'package:market/features/products/domain/repositories/products_repositories.dart';

import '../../data/models/product_model.dart';

class AddProductUseCase {
  late final ProductsRepositories repositories;

  AddProductUseCase(this.repositories);

  // the call function will execute when use object of the class
  Future<void> call(ProductModel product) async {
    return await repositories.addProduct(product);
  }
}
