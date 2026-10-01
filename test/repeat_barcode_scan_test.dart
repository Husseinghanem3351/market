import 'package:flutter_test/flutter_test.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/products/data/models/tier_price_model.dart';
import 'package:market/features/sales/data/models/sale_model.dart';
import 'package:market/global/global.dart';

class MockSalesCubit {
  List<SaleModel> sales = [];
  List<ProductModel> products = [];
  List<double> quantities = [];
  double salesScreenPrice = 0;

  String? _lastScannedBarcode;
  DateTime? _lastScanTime;

  double _calculateItemPrice(ProductModel product, double quantity, double basePiecePrice) {
    double minPrice = minimumPrice ?? 500;
    double p = basePiecePrice * quantity;
    p += (minPrice - (p % minPrice)) == minPrice ? 0 : minPrice - (p % minPrice);
    return p;
  }

  Future<void> searchProduct(
    String barcode,
    bool? isAdmin,
    ProductModel mockProduct, {
    DateTime? overrideNow,
  }) async {
    String cleanBarcode = barcode.trim();
    if (cleanBarcode.isEmpty) return;

    final now = overrideNow ?? DateTime.now();
    if (_lastScannedBarcode == cleanBarcode &&
        _lastScanTime != null &&
        now.difference(_lastScanTime!).inMilliseconds < 300) {
      return;
    }
    _lastScannedBarcode = cleanBarcode;
    _lastScanTime = now;

    double piecePrice = (isAdmin == true)
        ? mockProduct.buyingPrice + (mockProduct.sellingPrice - mockProduct.buyingPrice) / 2
        : mockProduct.sellingPrice;

    bool isThere = false;
    for (int i = 0; i < sales.length; i++) {
      if (sales[i].productId == mockProduct.id) {
        salesScreenPrice -= sales[i].price;
        sales[i].quantity++;
        sales[i].price = _calculateItemPrice(products[i], sales[i].quantity, piecePrice);
        sales[i].piecePrice = piecePrice;
        salesScreenPrice += sales[i].price;
        isThere = true;
        break;
      }
    }
    if (!isThere) {
      double itemPrice = _calculateItemPrice(mockProduct, 1, piecePrice);
      SaleModel saleModel = SaleModel(
        productId: mockProduct.id!,
        quantity: 1,
        price: itemPrice,
        buyingPrice: mockProduct.buyingPrice,
        productName: mockProduct.name,
        piecePrice: piecePrice,
        userName: 'hussein',
      );
      sales.insert(0, saleModel);
      products.insert(0, mockProduct);
      quantities.insert(0, mockProduct.quantity);
      salesScreenPrice += itemPrice;
    }
  }

  void applyTierPrice(int index, double qty, double tierPrice) {
    if (index < 0 || index >= sales.length) return;
    salesScreenPrice -= sales[index].price;
    sales[index].quantity = qty;
    sales[index].price = tierPrice;
    salesScreenPrice += sales[index].price;
  }
}

void main() {
  group('Repeat Barcode Reader Scan Tests', () {
    test('Deduplicates simultaneous double-triggers on 1 physical scan', () async {
      minimumPrice = 500;
      final cubit = MockSalesCubit();
      final product = ProductModel(
        id: 100,
        name: 'Barcode Item',
        buyingPrice: 800,
        sellingPrice: 1500,
        dollarPrice: 0,
        packageQuantity: 1,
        packagePrice: 0,
        buyingDollarPrice: 0,
        quantity: 50,
      );

      final scanTime1 = DateTime.now();
      await cubit.searchProduct('  629100012345  \n', false, product, overrideNow: scanTime1);
      await cubit.searchProduct('629100012345', false, product, overrideNow: scanTime1.add(const Duration(milliseconds: 5)));

      expect(cubit.sales.length, 1);
      expect(cubit.sales[0].quantity, 1.0);
      expect(cubit.sales[0].price, 1500.0);
      expect(cubit.salesScreenPrice, 1500.0);
    });

    test('Searches use piece price, explicit tier selection applies tier price', () async {
      minimumPrice = 500;
      final cubit = MockSalesCubit();
      final product = ProductModel(
        id: 200,
        name: 'Tier Barcode Item',
        buyingPrice: 1000,
        sellingPrice: 2000,
        dollarPrice: 0,
        packageQuantity: 1,
        packagePrice: 0,
        buyingDollarPrice: 0,
        quantity: 100,
        tierPrices: [
          TierPriceModel(quantity: 3, price: 4500),
        ],
      );

      var now = DateTime.now();

      // Scan 1
      await cubit.searchProduct('999000111', false, product, overrideNow: now);
      expect(cubit.sales[0].quantity, 1.0);
      expect(cubit.sales[0].price, 2000.0);

      // Explicitly select Tier 3 (3 for 4500)
      cubit.applyTierPrice(0, 3, 4500);
      expect(cubit.sales[0].quantity, 3.0);
      expect(cubit.sales[0].price, 4500.0);
      expect(cubit.salesScreenPrice, 4500.0);
    });
  });
}
