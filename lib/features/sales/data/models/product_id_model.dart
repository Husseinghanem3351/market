
class ProductIdModel {
  final int id;
  final String productId;
  final int productIdNumber;

  ProductIdModel({
    required this.id,
    required this.productId,
    required this.productIdNumber,
  });

  factory ProductIdModel.fromJson(Map<String, dynamic> json) {
    return ProductIdModel(
      id: json['id'],
      productId: json['productId'],
      productIdNumber: json['productIdNumber'],
    );
  }
}

class ImeiModel {
  final int id;
  final String imei1;
  final String imei2;
  final int productIdNumber;
  final int purchaseId;

  ImeiModel({
    required this.id,
    required this.imei1,
    required this.imei2,
    required this.productIdNumber,
    required this.purchaseId,
  });

  factory ImeiModel.fromJson(Map<String, dynamic> json) {
    return ImeiModel(
      id: json['id'],
      imei1: json['imei'],
      imei2: json['imei'],
      productIdNumber: json['productIdNumber'],
      purchaseId: json['purchaseId'],
    );
  }
}