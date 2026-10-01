import 'package:flutter/cupertino.dart';
import 'package:market/features/products/data/models/product_operation_model.dart';
import 'package:market/features/purchase/data/data_sources/purchase_local_data_sources.dart';
import 'package:market/features/purchase/data/models/company_model.dart';
import 'package:market/features/purchase/data/models/purchase_model.dart';

import '../../domain/repositories/purchases_repositories.dart';

class PurchasesRepositoriesImplementation extends PurchasesRepositories {
  PurchaseLocalDataSources purchaseLocalDataSources =
      PurchaseLocalDataSourceImplementation();

  @override
  Future<void> addPurchase(PurchaseModel purchaseModel, ) async {
    purchaseLocalDataSources.addPurchase(purchaseModel,);
  }

  @override
  Future<void> deletePurchase(PurchaseModel purchaseModel) async {
    purchaseLocalDataSources.deletePurchase(purchaseModel);
  }

  @override
  Future<void> addPurchasesInvoice({
    required String note,
    required double price,
    required int? companyId,
    required double? payingAmount,
    required List<PurchaseModel> purchases,
  }) async {
    purchaseLocalDataSources.addPurchasesInvoice(
      note: note,
      price: price,
      companyId: companyId,
      payingAmount: payingAmount,
      purchases: purchases,
    );
  }

  @override
  Future<void> updatePurchase(PurchaseModel purchaseModel) async {
    purchaseLocalDataSources.updatePurchase(purchaseModel);
  }


  @override
  Future<List<PurchaseModel>?> getPurchases() async {
    return purchaseLocalDataSources.getPurchases();
  }

  @override
  Future<List<PurchaseModel>?> getProductPurchases(int productId) async {
    return purchaseLocalDataSources.getProductPurchases(productId);
  }

  @override
  Future<List<ProductOperationModel>?> getPurchaseOperations(int productId) {
    return purchaseLocalDataSources.getPurchasesOperations(productId);
  }

  @override
  Future<List<PurchaseModel>?> getDayPurchases(String date) {
    return purchaseLocalDataSources.getDayPurchases(date);
  }

  @override
  Future<bool> checkBarcode(String barcode, BuildContext context) {
    return purchaseLocalDataSources.checkBarcode(barcode, context);
  }

  @override
  Future<bool> checkName(String name, BuildContext context) {
    return purchaseLocalDataSources.checkName(name, context);
  }

  @override
  Future<void> addNewCompany(String name) async {
    purchaseLocalDataSources.addNewCompany(name);
  }

  @override
  Future<List<CompanyModel >> getCompanies(String name) {
    return purchaseLocalDataSources.getCompanies();
  }
}
