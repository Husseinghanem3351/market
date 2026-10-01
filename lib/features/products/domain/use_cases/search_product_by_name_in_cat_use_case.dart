import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/products/domain/repositories/products_repositories.dart';

class SearchProductByNameInCatUseCase {
  late final ProductsRepositories repositories;

  SearchProductByNameInCatUseCase(this.repositories);

  // the call function will execute when use object of the class
  Future<List<ProductModel>?> call(String name,int catId) async {
    return await repositories.searchProductsByNameInCat(name,catId);
  }
}
