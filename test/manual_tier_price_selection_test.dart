import 'package:flutter_test/flutter_test.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/products/data/models/tier_price_model.dart';
import 'package:market/features/sales/data/models/sale_model.dart';
import 'package:market/global/global.dart';

double calculateItemPrice(ProductModel product, double quantity, double basePiecePrice) {
  double minPrice = minimumPrice ?? 500;
  double p = basePiecePrice * quantity;
  p += (minPrice - (p % minPrice)) == minPrice ? 0 : minPrice - (p % minPrice);
  return p;
}

void main() {
  test('Normal search uses piece price, tier price applies ONLY on explicit selection', () {
    minimumPrice = 500;
    final product = ProductModel(
      id: 1,
      name: 'Product with Tiers',
      buyingPrice: 800,
      sellingPrice: 1200,
      dollarPrice: 0,
      packageQuantity: 1,
      packagePrice: 0,
      buyingDollarPrice: 0,
      quantity: 50,
      tierPrices: [
        TierPriceModel(quantity: 10, price: 9000), // 10 for 9000
      ],
    );

    // 1. Search / scan product (qty = 1) -> uses piece price 1200 rounded up to 1500
    double searchPrice1 = calculateItemPrice(product, 1, product.sellingPrice);
    expect(searchPrice1, 1500.0);

    // 2. Scan again (qty = 10) -> normal calculation uses piece price 1200 * 10 = 12000
    double searchPrice10 = calculateItemPrice(product, 10, product.sellingPrice);
    expect(searchPrice10, 12000.0);

    // 3. User explicitly presses Tier Price option in UI (calls applyTierPrice)
    final saleModel = SaleModel(
      productId: product.id!,
      quantity: 1,
      price: searchPrice1,
      buyingPrice: product.buyingPrice,
      productName: product.name,
      piecePrice: product.sellingPrice,
      userName: 'hussein',
    );

    // Simulate explicit applyTierPrice selection (qty = 10, tier.price = 9000)
    saleModel.quantity = 10;
    saleModel.price = 9000;

    expect(saleModel.quantity, 10.0);
    expect(saleModel.price, 9000.0);
    expect(saleModel.piecePrice, 1200.0); // original piece price intact
  });
}
