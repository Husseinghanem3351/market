import 'package:market/features/purchase/data/models/purchase_model.dart';

import '../repositories/purchases_repositories.dart';

class GetDayPurchasesUseCase {
  late final PurchasesRepositories repositories;

  GetDayPurchasesUseCase(this.repositories);

  // the call function will execute when use object of the class
  Future<List<PurchaseModel>?> call(String date) async {
    return await repositories.getDayPurchases(date);
  }
}
