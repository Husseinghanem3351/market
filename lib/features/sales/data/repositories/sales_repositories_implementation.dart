import 'package:market/features/products/data/models/product_operation_model.dart';
import 'package:market/features/sales/data/data_sources/sales_local_data_sources.dart';
import 'package:market/features/sales/data/models/sale_model.dart';

import '../../domain/repositories/sales_repositories.dart';

class SalesRepositoriesImplementation extends SalesRepositories {
  SalesLocalDataSources salesLocalDataSources=SalesLocalDataSourceImplementation();


  @override
  Future<void> updateSale(SaleModel saleModel) async {
    salesLocalDataSources.updateSale(saleModel);
  }

  @override
  Future<List<SaleModel>?> getProductSales(int productId) async{
   return await salesLocalDataSources.getSalesProduct(productId);
  }

  @override
  Future<List<ProductOperationModel>?> getSalesOperations(int productId) async{
    return await salesLocalDataSources.getSalesOperations(productId);
  }
}
