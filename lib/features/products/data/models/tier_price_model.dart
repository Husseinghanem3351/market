import 'package:market/global/global_methods.dart';

class TierPriceModel {
  final int? id;
  final int? productId;
  final double quantity;
  final double price;

  TierPriceModel({
    this.id,
    this.productId,
    required this.quantity,
    required this.price,
  });

  factory TierPriceModel.fromJson(Map<String, dynamic> json) {
    return TierPriceModel(
      id: json['id'],
      productId: json['productId'],
      quantity: parseDouble(json['quantity']),
      price: parseDouble(json['price']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (productId != null) 'productId': productId,
      'quantity': quantity,
      'price': price,
    };
  }
}
