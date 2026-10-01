import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/products/data/models/tier_price_model.dart';

double calculateTierPrice(ProductModel product, double qty, {double? basePiecePrice}) {
  if (product.tierPrices == null || product.tierPrices!.isEmpty) {
    return (basePiecePrice ?? product.sellingPrice) * qty;
  }

  final sortedTiers = List<TierPriceModel>.from(product.tierPrices!)
    ..sort((a, b) => a.quantity.compareTo(b.quantity));

  // 1. Exact quantity match
  for (var tier in sortedTiers) {
    if (tier.quantity == qty) {
      return tier.price;
    }
  }

  // 2. Bracket match (qty >= tier.quantity)
  TierPriceModel? matchedTier;
  for (var tier in sortedTiers) {
    if (tier.quantity <= qty) {
      matchedTier = tier;
    }
  }

  if (matchedTier != null) {
    double unitRate = matchedTier.price / matchedTier.quantity;
    return matchedTier.price + (qty - matchedTier.quantity) * unitRate;
  }

  // 3. Sub-lowest tier fallback (qty < lowestTier.quantity): use standard base price
  double unitPrice = basePiecePrice ?? product.sellingPrice;
  return unitPrice * qty;
}
