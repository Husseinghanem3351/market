import 'package:flutter/cupertino.dart';
import 'package:market/features/products/data/models/product_operation_model.dart';

import '../../data/models/purchase_model.dart';

abstract class PurchasesRepositories
{
  Future<void> addPurchase(PurchaseModel purchaseModel,);
  Future<List<PurchaseModel>?> getPurchases();
  Future<List<PurchaseModel>?> getDayPurchases(String date);
  Future<List<PurchaseModel>?> getProductPurchases(int productId);
  Future<List<ProductOperationModel>?> getPurchaseOperations(int productId);
  Future<void> updatePurchase(PurchaseModel purchaseModel);
  Future<void> deletePurchase(PurchaseModel purchaseModel);
  Future<bool> checkBarcode(String barcode,BuildContext context);
  Future<bool> checkName(String name,BuildContext context);
  Future<void> addNewCompany(String name);
  Future<void> getCompanies(String name);
  Future<void> addPurchasesInvoice({
    required String note,
    required double price,
    required int? companyId,
    required double? payingAmount,
    required List<PurchaseModel> purchases,

  });
}