import 'package:flutter/cupertino.dart';
import '../repositories/purchases_repositories.dart';

class CheckNameUseCase {
  late final PurchasesRepositories repositories;

  CheckNameUseCase(this.repositories);

  // the call function will execute when use object of the class
  Future<bool> call(String name,BuildContext context) async {
    return await repositories.checkName(name,context);
  }
}
