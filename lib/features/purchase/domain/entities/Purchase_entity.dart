class PurchaseEntity {
  final int? id;
  final String productName;
   int? productId;
  final String userName;
  final String dateAndTime;
  final double quantity;
  final double buyingPrice;
  final double sellingPrice;
  final double? dollarPrice;
  final double? buyingDollarPrice;
  final double? packagePrice;
  final List<String>? barcodes;
  final int? package;
  final int? categoryId;
   int? purchaseInvoice;

  PurchaseEntity( {
    this.purchaseInvoice,
    this.categoryId,
    this.buyingDollarPrice,
    this.barcodes,
    required this.userName,
    required this.dateAndTime,
    this.id,
     this.productId,
    required this.quantity,
    required this.sellingPrice,
    required this.buyingPrice,
    required this.productName,
    this.dollarPrice,
    this.packagePrice,
    this.package,
  });
}
