import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/products/domain/repositories/products_repositories.dart';

class SearchProductIdUseCase {
  late final ProductsRepositories repositories;

  SearchProductIdUseCase(this.repositories);

  // the call function will execute when use object of the class
  Future<ProductModel?> call(int id) async {
    return await repositories.searchProductId(id);
  }
}
