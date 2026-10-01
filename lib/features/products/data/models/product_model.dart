import 'package:market/features/products/domain/entities/product_entity.dart';
import 'package:market/global/global_methods.dart';

class ProductModel extends ProductEntity {
  ProductModel({
    super.id,
    required super.name,
    required super.quantity,
    required super.buyingPrice,
    required super.sellingPrice,
    required super.dollarPrice,
    required super.packageQuantity,
    required super.packagePrice,
    required super.buyingDollarPrice,
    super.categoryId,
    super.barcodes,
    super.tierPrices,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      categoryId: json['categoryId'],
      buyingDollarPrice: json['buyingPriceDollar'] != null
          ? parseDouble(json['buyingPriceDollar'])
          : null,
      quantity: parseDouble(json['quantity']),
      id: json['id'],
      name: json['name'] ?? '',
      buyingPrice: parseDouble(json['buyingPrice']),
      sellingPrice: parseDouble(json['sellingPrice']),
      dollarPrice: json['dollarPrice'] != null
          ? parseDouble(json['dollarPrice'])
          : null,
      packageQuantity: json['packageQuantity'] != null
          ? int.tryParse(json['packageQuantity'].toString())
          : null,
      packagePrice: json['packagePrice'] != null
          ? parseDouble(json['packagePrice'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'quantity': quantity,
      'categoryId': categoryId,
      'name': name,
      'sellingPrice': sellingPrice,
      'buyingPrice': buyingPrice,
      'packageQuantity': packageQuantity,
      'dollarPrice': dollarPrice,
      'packagePrice': packagePrice,
      'buyingPriceDollar': buyingDollarPrice,
    };
  }
}
