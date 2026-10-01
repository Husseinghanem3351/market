# Product Search Methods in Sales Screen (شاشة المبيعات / الكاشير)

In the Sales Screen (`SalesScreen`), product searching and adding to the active invoice is handled via three main methods in `SalesCubit` (`lib/features/sales/presentation/cubit/cubit.dart`).

---

## Overview of Search Methods

| Method | Trigger UI / Event | Domain Use Case | Description |
| :--- | :--- | :--- | :--- |
| `searchProduct` | `SearchWidget` input field or `BarcodeScannerListener` (Hardware Scanner) | `ProductsUseCases.searchProductUseCase(barcode)` | Searches by product barcode string. |
| `searchByName` | `SearchByNameWidget` input field | `ProductsUseCases.searchProductByNameUseCase(name)` | Searches matching products by name with a 500ms debounce timer. |
| `searchProductId` | `SearchProductsWidget` (Tapping a product card) | `ProductsUseCases.searchProductIdUseCase(id)` | Fetches product by ID and adds/increments it in the sales list. |

---

## 1. Search by Barcode: `searchProduct`

**Location:** `lib/features/sales/presentation/cubit/cubit.dart`

**UI Triggers:**
- Hardware barcode scanner via `BarcodeScannerListener` in `SalesScreen` (`lib/features/sales/presentation/screens/sales.dart`).
- Manual barcode input submission via `SearchWidget` (`lib/features/sales/presentation/widgets/search_widget.dart`).

**Code Implementation:**
```dart
Future<void> searchProduct(
  String barcode,
  bool? isAdmin,
) async {
  try {
    ProductModel? product =
        await ProductsUseCases.searchProductUseCase(barcode);
    if (product != null) {
      double piecePrice = (isAdmin == true)
          ? product.buyingPrice + (product.sellingPrice - product.buyingPrice) / 2
          : product.sellingPrice;

      bool isThere = false;
      for (int i = 0; i < sales.length; i++) {
        if (sales[i].productId == product.id) {
          SalesScreen.price -= sales[i].price;
          sales[i].quantity++;
          sales[i].price = _calculateItemPrice(products[i], sales[i].quantity, piecePrice);
          SalesScreen.price += sales[i].price;
          isThere = true;
          break;
        }
      }
      if (!isThere) {
        double itemPrice = _calculateItemPrice(product, 1, piecePrice);
        SaleModel saleModel = SaleModel(
          productId: product.id!,
          quantity: 1,
          price: itemPrice,
          buyingPrice: product.buyingPrice,
          productName: product.name,
          piecePrice: piecePrice,
          userName: 'hussein',
        );
        sales.insert(0, saleModel);
        products.insert(0, product);
        quantities.insert(0, product.quantity);
        SalesScreen.price += itemPrice;
      }
    }
  } catch (error) {
    if (kDebugMode) {
      print(error);
    }
  }
  SalesScreen.searchController.clear();
  emit(AddProductToSalesState());
}
```

---

## 2. Search by Name: `searchByName`

**Location:** `lib/features/sales/presentation/cubit/cubit.dart`

**UI Trigger:**
- `SearchByNameWidget` (`lib/features/sales/presentation/widgets/search_by_name_widget.dart`) on text change.

**Code Implementation:**
```dart
Timer? debounce;

Future<void> searchByName(
  String name,
) async {
  if (debounce?.isActive ?? false) {
    debounce!.cancel();
  }
  debounce = Timer(
    const Duration(milliseconds: 500),
    () async {
      productsByName =
          await ProductsUseCases.searchProductByNameUseCase(name);
      emit(SearchByNameState());
    },
  );
}
```

---

## 3. Search / Select by Product ID: `searchProductId`

**Location:** `lib/features/sales/presentation/cubit/cubit.dart`

**UI Trigger:**
- Tapping a product grid card in `SearchProductsWidget` (`lib/features/sales/presentation/widgets/search_products_widget.dart`).

**Code Implementation:**
```dart
Future<void> searchProductId(
  int id,
  bool? isAdmin,
) async {
  try {
    ProductModel? product = await ProductsUseCases.searchProductIdUseCase(id);
    if (product != null) {
      double piecePrice = (isAdmin == true)
          ? product.buyingPrice + (product.sellingPrice - product.buyingPrice) / 2
          : product.sellingPrice;

      bool isThere = false;
      for (int i = 0; i < sales.length; i++) {
        if (sales[i].productId == product.id) {
          SalesScreen.price -= sales[i].price;
          sales[i].quantity++;
          sales[i].price = _calculateItemPrice(products[i], sales[i].quantity, piecePrice);
          SalesScreen.price += sales[i].price;
          isThere = true;
          break;
        }
      }
      if (!isThere) {
        double itemPrice = _calculateItemPrice(product, 1, piecePrice);
        SaleModel saleModel = SaleModel(
          productId: product.id!,
          quantity: 1,
          price: itemPrice,
          buyingPrice: product.buyingPrice,
          productName: product.name,
          piecePrice: piecePrice,
          userName: 'hussein',
        );
        products.insert(0, product);
        sales.insert(0, saleModel);
        quantities.insert(0, product.quantity);
        SalesScreen.price += itemPrice;
      }
    }
  } catch (error) {
    if (kDebugMode) {
      print(error);
    }
  }
  SalesScreen.searchController.clear();
  emit(AddProductToSalesState());
}
```

---

## Price Calculation Helper: `_calculateItemPrice`

When items are searched and added, item pricing is calculated considering tier prices or minimum rounding:

```dart
double _calculateItemPrice(ProductModel product, double quantity, double basePiecePrice) {
  if (product.tierPrices != null && product.tierPrices!.isNotEmpty) {
    return calculateTierPrice(product, quantity);
  } else {
    double minPrice = minimumPrice ?? 500;
    double p = basePiecePrice * quantity;
    p += (minPrice - (p % minPrice)) == minPrice ? 0 : minPrice - (p % minPrice);
    return p;
  }
}
```
