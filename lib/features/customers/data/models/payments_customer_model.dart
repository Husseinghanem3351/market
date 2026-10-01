import 'package:market/global/global_methods.dart';

class PaymentsCustomerModel {
  int id;
  int customerId;
  String date;
  double payAmount;

  PaymentsCustomerModel({
    required this.id,
    required this.date,
    required this.payAmount,
    required this.customerId,
  });

  factory PaymentsCustomerModel.fromJson(Map json) {
    return PaymentsCustomerModel(
      id: json['id'],
      date: json['date'] ?? '',
      payAmount: parseDouble(json['amount']),
      customerId: json['customerId'],
    );
  }
}
