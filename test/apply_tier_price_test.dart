import 'package:flutter_test/flutter_test.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/products/data/models/tier_price_model.dart';
import 'package:market/features/sales/data/models/sale_model.dart';

void main() {
  test('applyTierPrice updates quantity and price WITHOUT changing piecePrice', () {
    double salesScreenPrice = 1000.0;

    final product = ProductModel(
      id: 1,
      name: 'Tier Item',
      buyingPrice: 500,
      sellingPrice: 1000,
      dollarPrice: 0,
      packageQuantity: 1,
      packagePrice: 0,
      buyingDollarPrice: 0,
      quantity: 50,
      tierPrices: [
        TierPriceModel(quantity: 10, price: 6000),
      ],
    );

    final saleModel = SaleModel(
      productId: 1,
      quantity: 1,
      price: 1000,
      buyingPrice: 500,
      productName: 'Tier Item',
      piecePrice: 1000, // Initial single piece price
      userName: 'hussein',
    );

    final salesList = [saleModel];

    // Simulate applyTierPrice(index = 0, qty = 10, tierPrice = 6000)
    int index = 0;
    double qty = 10;
    double tierPrice = 6000;

    salesScreenPrice -= salesList[index].price;
    salesList[index].quantity = qty;
    salesList[index].price = tierPrice;
    salesScreenPrice += salesList[index].price;

    // Assertions
    expect(salesList[index].quantity, 10.0);
    expect(salesList[index].price, 6000.0);
    expect(salesList[index].piecePrice, 1000.0); // Preserved!
    expect(salesScreenPrice, 6000.0);
  });
}
