
import 'package:market/features/rewards/data/models/rewards_model.dart';
import 'package:market/features/rewards/domain/repositories/rewards_repositories.dart';

class GetSpecificRewardUseCase {
  late final RewardsRepositories repositories;

  GetSpecificRewardUseCase(this.repositories);

  // the call function will execute when use object of the class
  Future<List<RewardsModel>?> call(String date) async {
    return await repositories.getSpecificRewards(date);
  }
}
