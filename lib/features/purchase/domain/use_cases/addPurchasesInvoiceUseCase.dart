import 'package:market/features/purchase/data/models/purchase_model.dart';

import '../repositories/purchases_repositories.dart';

class AddPurchasesInvoiceUseCase {
  late final PurchasesRepositories repositories;

  AddPurchasesInvoiceUseCase(this.repositories);

  // the call function will execute when use object of the class
  Future<void> call({
    required String note,
    required double price,
    required int? companyId,
    required double? payingAmount,
    required List<PurchaseModel> purchases,
  }) async {
    return await repositories.addPurchasesInvoice(
        note: note,
        price: price,
        companyId: companyId,
        payingAmount: payingAmount,
        purchases: purchases);
  }
}
