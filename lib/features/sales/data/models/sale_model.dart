import 'package:market/features/sales/domain/entities/sale_entity.dart';

class InvoiceModel extends InvoiceEntity {
  InvoiceModel({
    required super.discount,
    super.id,
    required super.dateAndTime,
    required super.userName,
    required super.price,
    super.note,
    super.customerId,
    super.customerName,
    super.sales,
    super.status,
    required super.reward,
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    return InvoiceModel(
        note: json['note'],
        discount: json['discount'] ?? 0,
        dateAndTime: json['dateAndTime'],
        id: json['id'],
        status: json['status']??'paid',
        price: json['price'] ?? 0,
        userName: json['userName'],
        customerId: json['customerId'],
        customerName: json['customerName'],
        reward: json['reward'] ?? 0);
  }

  Map<String, dynamic> toJson() {
    if (reward == 0) {
      return {
        'dateAndTime': dateAndTime,
        'price': price,
        'userName': userName,
        'customerName': customerName,
        'customerId': customerId,
        'discount': discount,
      };
    }
    return {
      'note': note,
      'dateAndTime': dateAndTime,
      'price': price,
      'userName': userName,
      'customerName': customerName,
      'customerId': customerId,
      'discount': discount,
      'reward': reward,
      'status': status??'not paid',
    };
  }
}

class SaleModel extends SaleEntity {
  SaleModel({
    required super.productId,
    required super.quantity,
    required super.price,
    required super.productName,
    super.id,
    super.buyingPrice,
    required super.piecePrice,
    super.saleInvoice,
    required super.userName,
    super.customerId,
    super.customerName,
  });

  factory SaleModel.fromJson(Map<String, dynamic> json) {
    double piecePrice = json['price'] / json['quantity'];
    return SaleModel(
      productId: json['productId'],
      saleInvoice: json['saleInvoice'],
      quantity: double.parse(json['quantity'].toString()),
      price: json['price'],
      productName: json['productName'],
      id: json['id'],
      userName: json['userName'],
      customerName: json['customerName'],
      customerId: json['customerId'],
      piecePrice: piecePrice,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'saleInvoice': saleInvoice,
      'quantity': quantity,
      'price': price,
      'productName': productName,
      'userName': userName,
      'customerName': customerName,
      'customerId': customerId,
    };
  }
}
