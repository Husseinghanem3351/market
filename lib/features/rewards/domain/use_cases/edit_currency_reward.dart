import 'package:market/features/rewards/domain/repositories/rewards_repositories.dart';

class EditCurrencyReward {
  late final RewardsRepositories repositories;

  EditCurrencyReward(this.repositories);

  // the call function will execute when use object of the class
  Future<void> call(double percentage) async {
    return await repositories.updateReward(percentage);
  }
}
