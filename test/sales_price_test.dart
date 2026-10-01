import 'package:flutter_test/flutter_test.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/products/data/models/tier_price_model.dart';
import 'package:market/global/global.dart';

double calculateItemPrice(ProductModel product, double quantity, double basePiecePrice) {
  double minPrice = minimumPrice ?? 500;
  double p = basePiecePrice * quantity;
  p += (minPrice - (p % minPrice)) == minPrice ? 0 : minPrice - (p % minPrice);
  return p;
}

void main() {
  group('Standard product piece price calculation tests', () {
    test('Standard product without tier pricing (sellingPrice = 1000, minPrice = 500)', () {
      minimumPrice = 500;
      final product = ProductModel(
        id: 1,
        name: 'Test Product',
        buyingPrice: 800,
        sellingPrice: 1000,
        dollarPrice: 0,
        packageQuantity: 1,
        packagePrice: 0,
        buyingDollarPrice: 0,
        quantity: 10,
      );

      // Scan 1 (qty = 1)
      double price1 = calculateItemPrice(product, 1, product.sellingPrice);
      expect(price1, 1000.0);

      // Scan 2 (qty = 2)
      double price2 = calculateItemPrice(product, 2, product.sellingPrice);
      expect(price2, 2000.0);
    });

    test('Standard product with fractional or non-multiple price (sellingPrice = 1200, minPrice = 500)', () {
      minimumPrice = 500;
      final product = ProductModel(
        id: 1,
        name: 'Test Product',
        buyingPrice: 800,
        sellingPrice: 1200,
        dollarPrice: 0,
        packageQuantity: 1,
        packagePrice: 0,
        buyingDollarPrice: 0,
        quantity: 10,
      );

      // Scan 1 (qty = 1): 1200 rounded up to next 500 multiple => 1500
      double price1 = calculateItemPrice(product, 1, product.sellingPrice);
      expect(price1, 1500.0);

      // Scan 2 (qty = 2): 1200 * 2 = 2400 rounded up to next 500 multiple => 2500
      double price2 = calculateItemPrice(product, 2, product.sellingPrice);
      expect(price2, 2500.0);
    });
  });
}
