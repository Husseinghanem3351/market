import 'package:market/features/rewards/domain/entities/rewards_entity.dart';

class RewardsModel extends RewardsEntity {
  RewardsModel({
    super.id,
    required super.dateAndTime,
    required super.balance,
    required super.reward,
    required super.sales,
    required super.purchase,
  });

  factory RewardsModel.fromJson(Map<String, dynamic> json) {
    RewardsModel rewardsModel= RewardsModel(
      id: json['id'],
      reward: json['reward'],
      dateAndTime: json['dateAndTime'],
      balance: json['balance'],
      sales: json['sales'],
      purchase: json['purchases'],
    );
    return rewardsModel;
  }

  Map<String, dynamic> toJson() {
    return {
      'reward':reward,
      'dateAndTime': dateAndTime,
      'balance': balance,
      'sales': sales,
      'purchases': purchase
    };
  }
}
