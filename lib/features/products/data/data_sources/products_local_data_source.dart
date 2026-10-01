import 'package:flutter/foundation.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/products/data/models/tier_price_model.dart';
import 'package:market/features/products/domain/entities/category.dart';
import 'package:market/features/purchase/data/data_sources/purchase_local_data_sources.dart';
import 'package:market/global/global.dart';
import 'package:market/global/global_methods.dart';

import '../../../../global/database.dart';

// we need to get products and after this we will get sales for each one

abstract class ProductsLocalDataSource {
  Future<void> addProduct(ProductModel product);

  Future<List<ProductModel>?> getProducts();

  Future<List<ProductModel>?> getWrongQuantityProducts();

  Future<ProductModel?> searchProduct(String barcode);

  Future<ProductModel?> searchProductId(int productId);

  Future<List<ProductModel>?> searchProductByName(String name);

  Future<List<ProductModel>?> searchProductByNameInCategory(
      String name, int catID);

  Future<void> deleteProduct(int id);

  Future<void> updateProduct(
    ProductModel product,
  );

  Future<List<ProductModel>?> getCategoryProducts(int categoryId);

  Future<List<CategoryEntity>?> getCategories();

  Future<int> addCategory(CategoryEntity category);

  Future<void> editCategory(CategoryEntity category);

  Future<void> deleteCategory(int catId);

  Future<void> addProductsToCategories(List<int> productsId, int categoryId);

  Future<void> updateNewProducts(
    List<ProductModel> products,
    String name,
    double? dollarPrice,
    double? buyingDollarPrice,
    double buyingPrice,
    double sellingPrice,
    int? packageQuantity,
    double? packagePrice,
  );
}

class ProductsLocalDataSourceImplementation implements ProductsLocalDataSource {
  PurchaseLocalDataSources purchaseLocalDataSources =
      PurchaseLocalDataSourceImplementation();

  @override
  Future<void> addProduct(ProductModel product) async {
    try {
      final id = await database.transaction(
        (txn) => txn.insert(
          'productsNew',
          product.toJson(),
        ),
      );
      for (var element in product.barcodes!) {
        await database.transaction((txn) => txn.insert(
              'barcodes',
              {
                'productId': id,
                'barcode': element,
              },
            ));
      }
      await _saveTierPrices(id, product.tierPrices);
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
  }

  @override
  Future<void> deleteProduct(int id) async {
    try {
      database.rawDelete('delete from barcodes where productId = \'$id\'');
      database.rawDelete(
        'delete from productsNew where id = \'$id\'',
      );
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
  }

  Future<List<TierPriceModel>> _getTierPrices(int productId) async {
    final value = await database.rawQuery(
        'select * from productTierPrices where productId = ? order by quantity asc',
        [productId]);
    return value.map((e) => TierPriceModel.fromJson(e)).toList();
  }

  Future<void> _saveTierPrices(
      int productId, List<TierPriceModel>? tierPrices) async {
    await database.rawDelete(
        'delete from productTierPrices where productId = ?', [productId]);
    if (tierPrices != null) {
      for (var tier in tierPrices) {
        await database.transaction((txn) => txn.insert(
              'productTierPrices',
              {
                'productId': productId,
                'quantity': tier.quantity,
                'price': tier.price,
              },
            ));
      }
    }
  }

  @override
  Future<List<ProductModel>?> getProducts() async {
    try {
      final value = await database.rawQuery('select * from productsNew');
      List<ProductModel> products = [];
      for (var element in value) {
        ProductModel productModel = ProductModel.fromJson(element);
        final barcodesValue = await database.rawQuery(
            'select * from barcodes where productId = ${productModel.id}');
        List<String> barcodes = [];
        for (var b in barcodesValue) {
          barcodes.add(b['barcode'].toString());
        }
        productModel.barcodes = barcodes;
        productModel.tierPrices = await _getTierPrices(productModel.id!);
        products.add(productModel);
      }

      return products;
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
    return null;
  }

  @override
  Future<void> updateProduct(
    ProductModel product,
  ) async {
    try {
      if (product.barcodes != null && product.barcodes!.isNotEmpty) {
        database.rawDelete(
            'delete from barcodes where productId = \'${product.id}\'');
        for (var element in product.barcodes!) {
          await database.transaction((txn) => txn.insert(
                'barcodes',
                {
                  'productId': product.id,
                  'barcode': element,
                },
              ));
        }
      }
      await _saveTierPrices(product.id!, product.tierPrices);
      await database.rawUpdate('update productsNew set '
          'buyingPrice=${product.buyingPrice},'
          'name=\'${product.name}\','
          'quantity=${product.quantity},'
          'packageQuantity=${product.packageQuantity},'
          'dollarPrice=${product.dollarPrice},'
          'packagePrice=${product.packagePrice},'
          'buyingPriceDollar=${product.buyingDollarPrice},'
          'sellingPrice=${product.sellingPrice} '
          'where id =${product.id}');
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
  }

  @override
  Future<ProductModel?> searchProductId(int productId) async {
    try {
      final value = await database
          .rawQuery('select * from productsNew where id=\'$productId\'');
      if (value.isNotEmpty) {
        ProductModel productModel = ProductModel.fromJson(value[0]);
        final barcodes = await database.rawQuery(
            'select * from barcodes where productId = ${productModel.id}');
        productModel.barcodes = List.generate(
          barcodes.length,
          (index) => barcodes[index]['barcode'].toString(),
        );
        productModel.tierPrices = await _getTierPrices(productModel.id!);
        return productModel;
      }
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
    return null;
  }

  @override
  Future<ProductModel?> searchProduct(String barcode) async {
    try {
      final val = await database.rawQuery(
          'select productId from barcodes where barcode = ?', [barcode.trim()]);
      if (val.isNotEmpty) {
        final int productId = val[0]['productId'] as int;
        ProductModel? productModel = await searchProductId(productId);
        return productModel;
      }
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
    return null;
  }

  @override
  Future<List<ProductModel>?> searchProductByName(String name) async {
    try {
      final value = name.isEmpty || name == ' '
          ? []
          : await database.rawQuery(
              'select * from productsNew where name like \'%$name%\'');

      if (value.isNotEmpty) {
        List<ProductModel> products = [];
        for (var element in value) {
          ProductModel productModel = ProductModel.fromJson(element);
          final value = await database.rawQuery(
              'select * from barcodes where productId = ${productModel.id}');
          productModel.barcodes = List.generate(
            value.length,
            (index) => value[index]['barcode'].toString(),
          );
          productModel.tierPrices = await _getTierPrices(productModel.id!);
          products.add(productModel);
        }
        return products;
      } else {
        List<int> ids = await getCacheProducts() ?? [];
        List<ProductModel> products = [];
        for (var id in ids) {
          ProductModel? productModel = await searchProductId(id);
          if (productModel != null) {
            products.add(productModel);
          }
        }
        return products;
      }
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
    return null;
  }

  @override
  Future<List<ProductModel>?> getCategoryProducts(int categoryId) async {
    try {
      final value = await database
          .rawQuery('select * from productsNew where categoryId = $categoryId');

      if (value.isNotEmpty) {
        List<ProductModel> products = [];
        for (var element in value) {
          ProductModel productModel = ProductModel.fromJson(element);
          final value = await database.rawQuery(
              'select * from barcodes where productId = ${productModel.id}');
          List<String> barcodes = [];
          for (var element in value) {
            barcodes.add(element['barcode'].toString());
          }
          productModel.barcodes = barcodes;
          productModel.tierPrices = await _getTierPrices(productModel.id!);
          products.add(productModel);
        }
        return products;
      }
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
    return null;
  }

  @override
  Future<List<CategoryEntity>?> getCategories() async {
    try {
      final value = await database.rawQuery('select * from categories');

      if (value.isNotEmpty) {
        return value.map<CategoryEntity>((e) {
          return CategoryEntity(
              id: int.parse(e['id'].toString()),
              name: e['categoryName'].toString());
        }).toList();
      }
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
    }
    return null;
  }

  @override
  Future<int> addCategory(CategoryEntity category) async {
    int id = 0;
    try {
      id = await database.transaction(
        (txn) => txn.insert(
          'categories',
          {
            'categoryName': category.name,
          },
        ),
      );
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
    }
    return id;
  }

  @override
  Future<void> addProductsToCategories(
      List<int> productsId, int categoryId) async {
    try {
      await database.rawUpdate('update productsNew set '
          'categoryId =$Null '
          'where categoryId=\'$categoryId\'');
      for (var productId in productsId) {
        database.rawUpdate('update productsNew set '
            'categoryId =$categoryId '
            'where id=\'$productId\'');
      }
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
  }

  @override
  Future<void> deleteCategory(int catId) async {
    database.rawDelete(
      'delete from categories where id = \'$catId\'',
    );
    database.rawUpdate('update productsNew set '
        'categoryId= $Null '
        'where categoryId = $catId');
  }

  @override
  Future<void> editCategory(CategoryEntity category) async {
    database.rawUpdate('update categories set '
        'categoryName = \'${category.name}\' '
        'where id = ${category.id}');
  }

  @override
  Future<List<ProductModel>?> searchProductByNameInCategory(
      String name, int catID) async {
    try {
      final value = await database.rawQuery(
          'select * from productsNew where (categoryId != $catID or categoryId is Null) and name like \'%$name%\'');
      if (value.isNotEmpty) {
        List<ProductModel> products = [];
        for (var element in value) {
          ProductModel productModel = ProductModel.fromJson(element);
          final value = await database.rawQuery(
              'select * from barcodes where productId = ${productModel.id}');

          productModel.barcodes = List.generate(
            value.length,
            (index) => value[index]['barcode'].toString(),
          );
          productModel.tierPrices = await _getTierPrices(productModel.id!);
          products.add(productModel);
        }
        return products;
      }
    } catch (error) {
      if (kDebugMode) {
        print(error);
      }
    }
    return null;
  }

  @override
  Future<void> updateNewProducts(
    List<ProductModel> products,
    String name,
    double? dollarPrice,
    double? buyingDollarPrice,
    double buyingPrice,
    double sellingPrice,
    int? packageQuantity,
    double? packagePrice,
  ) async {
    List<String> barcodes = [];
    List<Map> sales = [];
    List<Map> purchases = [];
    double quantity = 0;
    for (final element in products) {
      quantity += element.quantity;
    }
    for (final p in products) {
      final val = await database
          .rawQuery('select barcode from barcodes where productId= ${p.id}');
      for (var element in val) {
        barcodes.add(element['barcode']!.toString());
      }
      await database.rawDelete('delete from barcodes where productId = \'${p.id}\'');
      await database.rawDelete(
        'delete from productsNew where id = \'${p.id}\'',
      );
      final List<Map> thisSales = await database
          .rawQuery('select * from salesNew where productId = \'${p.id}\'');
      final List<Map> thisPurchases = await database
          .rawQuery('select * from purchaseNew where productId = \'${p.id}\'');
      sales.addAll(thisSales);
      purchases.addAll(thisPurchases);
      await database.delete('salesNew', where: 'productId = \'${p.id}\'');
      await database.delete('purchaseNew', where: 'productId = \'${p.id}\'');
    }
    ProductModel product = ProductModel(
      name: name,
      quantity: quantity,
      buyingPrice: buyingPrice,
      sellingPrice: sellingPrice,
      dollarPrice: dollarPrice,
      packageQuantity: packageQuantity,
      packagePrice: packagePrice,
      buyingDollarPrice: buyingDollarPrice,
    );
    final id = await database.transaction(
      (txn) {
        return txn.insert(
          'productsNew',
          product.toJson(),
        );
      },
    );
    for (var element in barcodes) {
      await database.transaction((txn) => txn.insert(
            'barcodes',
            {
              'productId': id,
              'barcode': element,
            },
          ));
    }
    for (final element in sales) {
      await database.transaction(
        (txn) => txn.insert('salesNew', {
          'id': element['id'],
          'productName': element['productName'],
          'productId': id,
          'quantity': element['quantity'],
          'price': element['price'],
          'saleInvoice': element['saleInvoice'],
          'userName': element['userName'],
          'customerName': element['customerName'],
          'customerId': element['customerId'],
        }),
      );
    }
    for (final element in purchases) {
      await database.transaction((txn) => txn.insert(
            'purchaseNew',
            {
              'id': element['id'],
              'productName': element['productName'],
              'productId': id,
              'quantity': element['quantity'],
              'dateAndTime': element['dateAndTime'],
              'sellingPrice': element['sellingPrice'],
              'buyingPrice': element['buyingPrice'],
              'packageQuantity': element['packageQuantity'],
              'userName': element['userName'],
            },
          ));
    }
  }

  @override
  Future<List<ProductModel>?> getWrongQuantityProducts() async {
    final value = await database.rawQuery('select * from productsNew where quantity <= ${minimumQuantity??1} ');
    return value
        .map(
          (e) => ProductModel.fromJson(e),
        )
        .toList();
  }
}
