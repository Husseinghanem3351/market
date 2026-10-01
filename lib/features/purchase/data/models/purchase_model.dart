import 'package:market/features/purchase/domain/entities/Purchase_entity.dart';

class PurchaseModel extends PurchaseEntity {
  PurchaseModel({
    super.productId,
    required super.quantity,
    required super.buyingPrice,
    required super.sellingPrice,
    required super.productName,
    super.id,
    required super.userName,
    required super.dateAndTime,
    super.dollarPrice,
    super.buyingDollarPrice,
    super.package,
    super.packagePrice,
    super.barcodes,
    super.purchaseInvoice,
  });

  factory PurchaseModel.fromJson(Map<String, dynamic> json) {
    return PurchaseModel(
      buyingDollarPrice: json['buyingPriceDollar'],
      package: json['packageQuantity'],
      id: json['id'],
      productName: json['productName'],
      quantity: json['quantity'],
      sellingPrice: json['sellingPrice'],
      buyingPrice: json['buyingPrice'],
      userName: json['userName'],
      dateAndTime: json['dateAndTime'],
      productId: json['productId'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'purchaseInvoiceId':purchaseInvoice,
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'buyingPrice': buyingPrice,
      'sellingPrice': sellingPrice,
      'userName': userName,
      'dateAndTime': dateAndTime,
      'buyingPriceDollar': buyingDollarPrice,
    };
  }
}

class PurchasesInvoice {
  int? id;
  List<PurchaseModel> purchases;
  String dateAndTime;
  String note;
  String userName;
  double price;
  double payingAmount;

  PurchasesInvoice({
    required this.purchases,
    required this.payingAmount,
    required this.price,
    required this.note,
    required this.dateAndTime,
    required this.userName,
  });

}
