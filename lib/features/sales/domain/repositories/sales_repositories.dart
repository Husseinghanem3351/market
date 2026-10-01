import 'package:market/features/products/data/models/product_operation_model.dart';

import '../../data/models/sale_model.dart';

abstract class SalesRepositories {
  Future<void> updateSale(SaleModel saleModel);
  Future<List<SaleModel>?> getProductSales(int productId);
  Future<List<ProductOperationModel>?> getSalesOperations(int productId);
}