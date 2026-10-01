import 'package:market/features/products/data/models/tier_price_model.dart';

class ProductEntity {
  final int? id;
  int? categoryId;
  String name;
  double quantity;
  double buyingPrice;
  double sellingPrice;
  double? dollarPrice;
  double? buyingDollarPrice;
  int? packageQuantity;
  double? packagePrice;
  late List<String>? barcodes;
  List<TierPriceModel>? tierPrices;

  ProductEntity({
    this.categoryId,
    this.dollarPrice,
    this.buyingDollarPrice,
    this.packageQuantity,
    required this.id,
    required this.name,
    required this.quantity,
    required this.buyingPrice,
    required this.sellingPrice,
    required this.packagePrice,
    this.barcodes,
    this.tierPrices,
  });
}
