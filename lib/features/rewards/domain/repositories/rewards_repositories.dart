import '../../data/models/rewards_model.dart';

abstract class RewardsRepositories {
  Future<void> addReward(RewardsModel rewardModel);

  Future<void> updateReward(double percentage);

  Future<void> deleteReward(int id);

  Future<List<RewardsModel>?> getRewards();
  Future<List<RewardsModel>?> getSpecificRewards(String date);
}
