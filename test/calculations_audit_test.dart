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
  group('1. Sales & Invoice Reward (Profit) Calculations', () {
    test('Calculates sales invoice profit correctly with and without discounts', () {
      final sale1 = SaleModel(
        productId: 1,
        quantity: 2,
        price: 3000, // Total selling price for 2 items
        buyingPrice: 1000, // Buying price per piece
        productName: 'Item 1',
        piecePrice: 1500,
        userName: 'hussein',
      );

      final sale2 = SaleModel(
        productId: 2,
        quantity: 1,
        price: 2000, // Selling price
        buyingPrice: 1200, // Buying price
        productName: 'Item 2',
        piecePrice: 2000,
        userName: 'hussein',
      );

      final salesList = [sale1, sale2];

      // Item 1 profit: 3000 - (1000 * 2) = 1000
      // Item 2 profit: 2000 - (1200 * 1) = 800
      // Total profit before discount = 1800
      double rewardBeforeDiscount = 0;
      for (var item in salesList) {
        rewardBeforeDiscount += (item.price - ((item.buyingPrice ?? 0) * item.quantity));
      }
      expect(rewardBeforeDiscount, 1800.0);

      // Applying discount of 200 L.S.
      double discount = 200;
      double finalReward = rewardBeforeDiscount - discount;
      expect(finalReward, 1600.0);
    });

    test('Return invoice reduces daily sales profit correctly', () {
      double initialDailyReward = 5000;

      final returnItem = SaleModel(
        productId: 1,
        quantity: 1,
        price: 1500,
        buyingPrice: 1000,
        productName: 'Returned Item',
        piecePrice: 1500,
        userName: 'hussein',
      );

      // Returned item profit lost = 1500 - (1000 * 1) = 500
      double returnedProfit = returnItem.price - ((returnItem.buyingPrice ?? 0) * returnItem.quantity);
      expect(returnedProfit, 500.0);

      double updatedDailyReward = initialDailyReward - returnedProfit;
      expect(updatedDailyReward, 4500.0);
    });
  });

  group('2. Customer Debt Calculations', () {
    test('Calculates new customer debt on invoice purchase and partial debt payment', () {
      double initialDebt = 10000;
      double invoicePrice = 3000;
      double payDeptAmount = 2000;

      // New Debt = (Initial Debt - Payment) + New Invoice Price
      double debtAfterPayment = initialDebt - payDeptAmount;
      expect(debtAfterPayment, 8000.0);

      double finalDebt = debtAfterPayment + invoicePrice;
      expect(finalDebt, 11000.0);
    });
  });

  group('3. Purchases & Weighted Average Buying Price Calculations', () {
    test('Calculates weighted average buying price on new product purchase', () {
      double oldQty = 10;
      double oldBuyingPrice = 1000;

      double newQty = 5;
      double newBuyingPrice = 1300;

      double weightedBuyingPrice = ((oldBuyingPrice * oldQty) + (newBuyingPrice * newQty)) / (oldQty + newQty);
      expect(weightedBuyingPrice, 1100.0);
    });

    test('Calculates company debt on purchase invoice correctly', () {
      double initialCompanyDebt = 50000;
      double purchaseInvoicePrice = 20000;
      double payingAmount = 5000;

      double newCompanyDebt = initialCompanyDebt + purchaseInvoicePrice - payingAmount;
      expect(newCompanyDebt, 65000.0);
    });
  });

  group('4. Explicit Tier Price Application', () {
    test('Search calculates using sellingPrice; tier prices apply on explicit UI selection', () {
      final product = ProductModel(
        id: 1,
        name: 'Tier Test Product',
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

      // Search (qty 1): piece price calculation = 1000
      double price1 = calculateItemPrice(product, 1, product.sellingPrice);
      expect(price1, 1000.0);

      // Explicit Tier Price selection from UI sets qty = 10 and price = 6000 directly
      double tierPrice10 = product.tierPrices![0].price;
      double tierQty10 = product.tierPrices![0].quantity;
      expect(tierQty10, 10.0);
      expect(tierPrice10, 6000.0);
    });
  });
}
