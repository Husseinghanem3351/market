import 'package:flutter/cupertino.dart';

import '../repositories/purchases_repositories.dart';

class CheckBarcodeUseCase {
  late final PurchasesRepositories repositories;

  CheckBarcodeUseCase(this.repositories);

  // the call function will execute when use object of the class
  Future<bool> call(String barcode,BuildContext context) async {
    return await repositories.checkBarcode(barcode,context);
  }
}
