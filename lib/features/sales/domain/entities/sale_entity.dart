import 'package:market/features/sales/data/models/sale_model.dart';

class InvoiceEntity {
  final int? id;
  final String dateAndTime;
  final String? note;
  double price;
  String? status;
  final double reward;
  final String userName;
   String? customerName;
   int? customerId;
   List<SaleModel>? sales;
   final double discount;

  InvoiceEntity({required this.discount,
    this.sales,
    this.status,
    required this.userName,
    this.customerName,
    this.customerId,
    this.id,
    required this.dateAndTime,
    required this.price, this.note, required this.reward,
  });
}

class SaleEntity {
  final int? id;
   String productName;
  final int productId;
   double quantity;
   double price;
   double? buyingPrice;
   double piecePrice;
  final String userName;
  final String? customerName;
  final int? customerId;
  int? saleInvoice;
  // final String? barcode;

  SaleEntity( {
    // this.barcode,
    required this.userName,
    this.customerName,
    this.buyingPrice,
    this.customerId,
    required this.piecePrice,
    this.id,
    this.saleInvoice,
    required this.productId,
    required this.quantity,
    required this.price,
    required this.productName,
  });
}
