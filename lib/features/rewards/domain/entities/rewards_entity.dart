class RewardsEntity {
  final int? id;
  final String dateAndTime;
  final double balance;
  final double sales;
  final double reward;
  final double purchase;

  RewardsEntity( {
    required this.balance,
    required this.sales,
    required this.purchase,
    required this.dateAndTime,
    this.id, required this.reward,
  });
}
