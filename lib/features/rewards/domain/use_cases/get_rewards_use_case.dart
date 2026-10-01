
import 'package:market/features/rewards/data/models/rewards_model.dart';
import 'package:market/features/rewards/domain/repositories/rewards_repositories.dart';

class GetRewardsUseCase {
  late final RewardsRepositories repositories;

  GetRewardsUseCase(this.repositories);

  // the call function will execute when use object of the class
  Future<List<RewardsModel>?> call() async {
    return await repositories.getRewards();
  }
}
