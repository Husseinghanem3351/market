import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/customers/data/models/customer_model.dart';
import 'package:market/features/customers/presentation/cubit/cubit.dart';
import 'package:market/features/customers/presentation/cubit/states.dart';
import 'package:market/features/payment/data/models/payment_model.dart';
import 'package:market/features/payment/presentation/cubit/cubit.dart';
import 'package:market/features/payment/presentation/cubit/states.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/products/domain/entities/category.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/cubit/states.dart';
import 'package:market/features/purchase/data/data_sources/purchase_local_data_sources.dart';
import 'package:market/features/purchase/data/models/company_model.dart';
import 'package:market/features/purchase/presentation/cubit/cubit.dart';
import 'package:market/features/purchase/presentation/cubit/states.dart';
import 'package:market/features/sales/presentation/cubit/cubit.dart';
import 'package:market/features/sales/presentation/screens/sales.dart';
import 'package:market/global/flutter_secure_storage.dart';
import 'package:market/global/global.dart';
import 'package:market/global/use_cases.dart';
import 'package:market/global/widgets/default_button.dart';
import 'package:market/global/widgets/default_text_form_field.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'database.dart';

void navigateTo(BuildContext context, Widget screen) {
  Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => screen,
      ));
}

void navigateAndFinish(BuildContext context, Widget screen) {
  Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => screen,
      ),
      (route) => false);
}

void openTab() {}

Future<FilePickerResult?> pickFile() async {
  FilePickerResult? result = await FilePicker.platform.pickFiles();
  return result;
}

Future<bool?> insureDialog(BuildContext context, String text) {
  return showDialog(
      context: context,
      builder: (context) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: Text(
                'هل انت متأكد؟',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium!
                    .copyWith(color: Colors.black),
              ),
              content: Text(
                text,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium!
                    .copyWith(color: Colors.black),
              ),
              actions: [
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: .2),
                          borderRadius: BorderRadius.circular(10)),
                      child: TextButton(
                        child: const Text('إلغاء'),
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      child: const Text('نعم'),
                      onPressed: () {
                        Navigator.of(context).pop(true);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ));
}

Future alertDialog(BuildContext context, String text) {
  return showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("تنبيه!"),
      content: Text(text),
      actions: [
        DefaultButton(
          textBtn: 'Cancel',
          onPressed: () {
            Navigator.of(context).pop();
          },
        )
      ],
    ),
  );
}

Future<bool?> editCategoryDialog(context, int id) {
  return showDialog(
      context: context,
      builder: (context) {
        TextEditingController nameCatController = TextEditingController();
        var textKey = GlobalKey<FormState>();
        return Form(
          key: textKey,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: SimpleDialog(
              title: const Text('تعديل اسم الصنف'),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: DefaultFormField(
                    validator: (p0) {
                      if (p0!.isEmpty) {
                        return 'this field should not empty';
                      }
                      return null;
                    },
                    controller: nameCatController,
                    labelText: 'الاسم',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      DefaultButton(
                        onPressed: () {
                          if (textKey.currentState!.validate()) {
                            ProductsCubit.get(context).editCategory(
                                CategoryEntity(
                                  id: id,
                                  name: nameCatController.text,
                                ),
                                context);
                            Navigator.of(context).pop(true);
                          }
                        },
                        textBtn: 'حفظ',
                      ),
                      DefaultButton(
                        onPressed: () {
                          nameCatController.clear();
                          Navigator.of(context).pop(false);
                        },
                        textBtn: 'الغاء',
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      });
}

Future<File?> pickDatabaseFile() async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.custom,
    allowedExtensions: ['db', 'sqlite'],
  );

  if (result != null && result.files.single.path != null) {
    return File(result.files.single.path!);
  }
  return null;
}

Future<double> getBalance() async {
  double balance = 0;
  List<ProductModel>? products = await ProductsUseCases.getProductsUseCase();
  for (var element in products!) {
    balance += element.quantity * element.buyingPrice;
  }
  return balance;
}

Future<void> storeAndGetReward() async {
  double balance = await getBalance();
  var value = await database.rawQuery(
      'select * from reward where dateAndTime like \'%${DateTime.now().toString().substring(0, 10)}%\'');
  if (value.isEmpty) {
    database.insert(
      'reward',
      {
        'dateAndTime': DateTime.now().toString().substring(0, 10),
        'balance': balance,
        'reward': 0,
        'purchases': 0,
        'sales': 0,
      },
    );
  }
}

Future<bool?> editSaleDialog(context, ProductModel product, int index) {
  return showDialog(
      context: context,
      builder: (context) {
        TextEditingController nameController =
            TextEditingController(text: product.name);
        TextEditingController quantityController =
            TextEditingController(text: product.quantity.toString());
        TextEditingController price =
            TextEditingController(text: product.sellingPrice.toString());
        TextEditingController dollarSellingPrice =
            TextEditingController(text: product.dollarPrice?.toString() ?? '');
        TextEditingController packageQuantity = TextEditingController(
            text: product.packageQuantity?.toString() ?? '');
        TextEditingController packagePrice =
            TextEditingController(text: product.packagePrice?.toString() ?? '');
        var textKey = GlobalKey<FormState>();
        return BlocConsumer<ProductsCubit, ProductsStates>(
          builder: (context, state) => Form(
            key: textKey,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: SimpleDialog(
                title: const Text('تعديل المنتج'),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: DefaultFormField(
                      validator: (p0) {
                        if (p0!.isEmpty) {
                          return 'this field should not empty';
                        }
                        return null;
                      },
                      controller: nameController,
                      labelText: 'الاسم',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: DefaultFormField(
                      readOnly: true,
                      validator: (p0) {
                        if (p0!.isEmpty) {
                          return 'this field should not empty';
                        }
                        return null;
                      },
                      controller: quantityController,
                      labelText: 'الكمية الموجودة',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: DefaultFormField(
                      validator: (p0) {
                        if (p0!.isEmpty) {
                          return 'this field should not empty';
                        }
                        return null;
                      },
                      controller: price,
                      labelText: 'سعر البيع',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: DefaultFormField(
                      controller: dollarSellingPrice,
                      labelText: 'سعر البيع بالدولار',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: DefaultFormField(
                      controller: packageQuantity,
                      labelText: 'كمية الطرد',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: DefaultFormField(
                      controller: packagePrice,
                      labelText: 'سعر الطرد',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        DefaultButton(
                          onPressed: () {
                            if (textKey.currentState!.validate()) {
                              product.name = nameController.text;
                              product.sellingPrice = double.parse(price.text);
                              product.packagePrice =
                                  double.tryParse(packagePrice.text);
                              product.packageQuantity =
                                  int.tryParse(packageQuantity.text);
                              product.quantity =
                                  double.parse(quantityController.text);
                              product.dollarPrice =
                                  double.tryParse(dollarSellingPrice.text);
                              ProductsCubit.get(context).editProduct(
                                product,
                                context,
                              );
                              SalesCubit.get(context)
                                  .editSale(index, product, false);
                              Navigator.of(context).pop(true);
                            }
                          },
                          textBtn: 'حفظ',
                        ),
                        DefaultButton(
                          onPressed: () {
                            nameController.clear();
                            SalesScreen.focusNode.requestFocus();
                            Navigator.of(context).pop(false);
                          },
                          textBtn: 'الغاء',
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
          listener: (context, state) {},
        );
      });
}

Future<bool?> editProductDialog(
  context,
  ProductModel product,
) {
  return showDialog(
      context: context,
      builder: (context) {
        TextEditingController nameController =
            TextEditingController(text: product.name);
        TextEditingController quantityController =
            TextEditingController(text: product.quantity.toString());
        TextEditingController price =
            TextEditingController(text: product.sellingPrice.toString());
        TextEditingController dollarSellingPrice =
            TextEditingController(text: product.dollarPrice?.toString() ?? '');
        TextEditingController packageQuantity = TextEditingController(
            text: product.packageQuantity?.toString() ?? '');
        TextEditingController packagePrice =
            TextEditingController(text: product.packagePrice?.toString() ?? '');
        var textKey = GlobalKey<FormState>();
        return BlocConsumer<ProductsCubit, ProductsStates>(
          builder: (context, state) => Form(
            key: textKey,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: SimpleDialog(
                title: const Text('تعديل المنتج'),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: DefaultFormField(
                      validator: (p0) {
                        if (p0!.isEmpty) {
                          return 'this field should not empty';
                        }
                        return null;
                      },
                      controller: nameController,
                      labelText: 'الاسم',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: DefaultFormField(
                      readOnly: true,
                      validator: (p0) {
                        if (p0!.isEmpty) {
                          return 'this field should not empty';
                        }
                        return null;
                      },
                      controller: quantityController,
                      labelText: 'الكمية الموجودة',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: DefaultFormField(
                      validator: (p0) {
                        if (p0!.isEmpty) {
                          return 'this field should not empty';
                        }
                        return null;
                      },
                      controller: price,
                      labelText: 'سعر البيع',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: DefaultFormField(
                      controller: dollarSellingPrice,
                      labelText: 'سعر البيع بالدولار',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: DefaultFormField(
                      controller: packageQuantity,
                      labelText: 'كمية الطرد',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: DefaultFormField(
                      controller: packagePrice,
                      labelText: 'سعر الطرد',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        DefaultButton(
                          onPressed: () {
                            if (textKey.currentState!.validate()) {
                              product.name = nameController.text;
                              product.sellingPrice = double.parse(price.text);
                              product.packagePrice =
                                  double.tryParse(packagePrice.text);
                              product.packageQuantity =
                                  int.tryParse(packageQuantity.text);
                              product.quantity =
                                  double.parse(quantityController.text);
                              product.dollarPrice =
                                  double.tryParse(dollarSellingPrice.text);
                              ProductsCubit.get(context).editProduct(
                                product,
                                context,
                              );
                              Navigator.of(context).pop(true);
                              ProductsCubit.get(context)
                                  .getRequiredAndWrongQuantityProducts();
                            }
                          },
                          textBtn: 'حفظ',
                        ),
                        DefaultButton(
                          onPressed: () {
                            nameController.clear();
                            Navigator.of(context).pop(false);
                          },
                          textBtn: 'الغاء',
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
          listener: (context, state) {},
        );
      });
}

/// Upload a copy of your local database file to Supabase Storage

/// Download the latest database backup from Supabase

Future<void> restoreDatabaseData() async {
  final file = await pickDatabaseFile();
  if (file != null) {
    database.rawDelete('delete from productsNew');
    database.rawDelete('delete from barcodes');
    database.rawDelete('delete from purchaseNew where id>=0');
    database.rawDelete('delete from salesNew where id>=0');
    database.rawDelete('delete from salesInvoicesNew where id>=0');
    Database oldDatabase = await openDatabase(file.path);
    final products = await oldDatabase.rawQuery('select * from productsNew');
    final invoices =
        await oldDatabase.rawQuery('select * from salesInvoicesNew');
    final categories = await oldDatabase.rawQuery('select * from categories');
    for (final element in products) {
      var id = await database.transaction(
        (txn) => txn.insert(
          'productsNew',
          {
            'name': element['name'],
            'quantity': element['quantity'],
            'sellingPrice': element['sellingPrice'],
            'buyingPrice': element['buyingPrice'],
            'packageQuantity': element['packageQuantity'],
            'categoryId': element['categoryId'],
            'packagePrice': element['packagePrice'],
            'buyingPriceDollar': element['buyingPriceDollar'],
            'dollarPrice': element['dollarPrice'],
          },
        ),
      );
      await database.transaction(
        (txn) => txn.insert(
          'barcodes',
          {
            'barcode': element['id'],
            'productId': id,
          },
        ),
      );
      final sales = await oldDatabase.rawQuery(
          'select * from salesNew where productId = \'${element['id']}\'');
      final purchases = await oldDatabase.rawQuery(
          'select * from purchaseNew where productId = \'${element['id']}\'');
      for (final sale in sales) {
        await database.transaction(
          (txn) => txn.insert('salesNew', {
            'id': sale['id'],
            'productName': sale['productName'],
            'productId': id,
            'quantity': sale['quantity'],
            'price': sale['price'],
            'saleInvoice': sale['saleInvoice'],
            'userName': sale['userName'],
            'customerName': sale['customerName'],
            'customerId': sale['customerId'],
          }),
        );
      }
      for (final purchase in purchases) {
        await database.transaction((txn) => txn.insert(
              'purchaseNew',
              {
                'id': purchase['id'],
                'productName': purchase['productName'],
                'productId': id,
                'quantity': purchase['quantity'],
                'dateAndTime': purchase['dateAndTime'],
                'sellingPrice': purchase['sellingPrice'],
                'buyingPrice': purchase['buyingPrice'],
                'packageQuantity': purchase['packageQuantity'],
                'userName': purchase['userName'],
              },
            ));
      }
    }
    for (final element in invoices) {
      await database.transaction(
        (txn) => txn.insert(
          'salesInvoicesNew',
          element,
        ),
      );
    }
    for (final element in categories) {
      await database.transaction(
        (txn) => txn.insert(
          'categories',
          element,
        ),
      );
    }
  }
}

Future<void> storeMarketName(context, bool change) async {
  if (change == false) {
    marketName = await SecureStorage.readValue(
      'name',
    );
  }
  if (marketName == null || change) {
    return showDialog(
        context: context,
        builder: (context) {
          TextEditingController nameController =
              TextEditingController(text: marketName);
          var textKey = GlobalKey<FormState>();
          return BlocConsumer<ProductsCubit, ProductsStates>(
            builder: (context, state) => Form(
              key: textKey,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Dialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: SizedBox(
                      width: 400,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor:
                                const Color(0xFF0D9488).withValues(alpha: 0.1),
                            child: const Icon(Icons.store,
                                color: Color(0xFF0D9488), size: 30),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'ضبط اسم المتجر والمحل',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'سيظهر هذا الاسم أعلى الفواتير والتقارير المطبوعة',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          DefaultFormField(
                            validator: (p0) {
                              if (p0 == null || p0.trim().isEmpty) {
                                return 'يرجى إدخال اسم المتجر';
                              }
                              return null;
                            },
                            controller: nameController,
                            labelText: 'اسم المتجر المطبوع',
                            hintText: 'أدخل اسم المتجر...',
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: DefaultButton(
                                  color: const Color(0xFF059669),
                                  onPressed: () async {
                                    if (textKey.currentState!.validate()) {
                                      await SecureStorage.writeValue(
                                        key: 'name',
                                        value: nameController.text,
                                      );
                                      marketName = nameController.text;
                                      nameController.clear();
                                      if (context.mounted) {
                                        Navigator.of(context).pop(false);
                                      }
                                    }
                                  },
                                  textBtn: 'حفظ التغييرات',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DefaultButton(
                                  color: Colors.grey.shade600,
                                  onPressed: () {
                                    nameController.clear();
                                    Navigator.of(context).pop(false);
                                  },
                                  textBtn: 'إلغاء',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            listener: (context, state) {},
          );
        });
  }
}

Future<void> storeMarketNumber(context, bool change) async {
  if (change == false) {
    marketNumber = await SecureStorage.readValue(
      'number',
    );
  }
  if (marketNumber == null || change) {
    return showDialog(
        context: context,
        builder: (context) {
          TextEditingController numberController =
              TextEditingController(text: marketNumber);
          var textKey = GlobalKey<FormState>();
          return BlocConsumer<ProductsCubit, ProductsStates>(
            builder: (context, state) => Form(
              key: textKey,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Dialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: SizedBox(
                      width: 400,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor:
                                const Color(0xFF0284C7).withValues(alpha: 0.1),
                            child: const Icon(Icons.phone,
                                color: Color(0xFF0284C7), size: 30),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'ضبط رقم هاتف المتجر',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'سيتم طباعة هذا الرقم أسفل الفواتير للتواصل مع الزبائن',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          DefaultFormField(
                            validator: (p0) {
                              if (p0 == null || p0.trim().isEmpty) {
                                return 'يرجى إدخال رقم الهاتف';
                              }
                              return null;
                            },
                            controller: numberController,
                            labelText: 'رقم هاتف المتجر',
                            hintText: 'أدخل رقم الهاتف...',
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: DefaultButton(
                                  color: const Color(0xFF059669),
                                  onPressed: () async {
                                    if (textKey.currentState!.validate()) {
                                      await SecureStorage.writeValue(
                                        key: 'number',
                                        value: numberController.text,
                                      );
                                      marketNumber = numberController.text;
                                      numberController.clear();
                                      if (context.mounted) {
                                        Navigator.of(context).pop(false);
                                      }
                                    }
                                  },
                                  textBtn: 'حفظ التغييرات',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DefaultButton(
                                  color: Colors.grey.shade600,
                                  onPressed: () {
                                    numberController.clear();
                                    Navigator.of(context).pop(false);
                                  },
                                  textBtn: 'إلغاء',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            listener: (context, state) {},
          );
        });
  }
}

Future<void> storeMinimumQuantity(context, bool change) async {
  if (change == false) {
    String? value = await SecureStorage.readValue(
      'minimumQuantity',
    );
    minimumQuantity = double.tryParse(value ?? 'null');
  }
  if (minimumQuantity == null || change) {
    return showDialog(
        context: context,
        builder: (context) {
          TextEditingController quantityController =
              TextEditingController(text: minimumQuantity?.toString() ?? '');
          var textKey = GlobalKey<FormState>();
          return BlocConsumer<ProductsCubit, ProductsStates>(
            builder: (context, state) => Form(
              key: textKey,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Dialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: SizedBox(
                      width: 400,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor:
                                const Color(0xFFD97706).withValues(alpha: 0.1),
                            child: const Icon(Icons.inventory_2,
                                color: Color(0xFFD97706), size: 30),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'تحديد الحد الأدنى لكمية المخزون',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'سيقوم النظام بتنبيهك بالمواد الناقصة عندما تقل الكمية عن هذا الحد',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          DefaultFormField(
                            validator: (p0) {
                              if (p0 == null || p0.trim().isEmpty) {
                                return 'يرجى إدخال أصل الكمية المطلوبة';
                              }
                              return null;
                            },
                            controller: quantityController,
                            labelText: 'الحد الأدنى للكمية',
                            hintText: 'أدخل الكمية...',
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: DefaultButton(
                                  color: const Color(0xFF059669),
                                  onPressed: () async {
                                    if (textKey.currentState!.validate()) {
                                      await SecureStorage.writeValue(
                                        key: 'minimumQuantity',
                                        value: quantityController.text,
                                      );
                                      minimumQuantity =
                                          double.tryParse(quantityController.text);
                                      if (context.mounted) {
                                        Navigator.of(context).pop(false);
                                      }
                                    }
                                  },
                                  textBtn: 'حفظ التغييرات',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DefaultButton(
                                  color: Colors.grey.shade600,
                                  onPressed: () {
                                    quantityController.clear();
                                    Navigator.of(context).pop(false);
                                  },
                                  textBtn: 'إلغاء',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            listener: (context, state) {},
          );
        });
  }
}

Future<void> storeBackUpPath(
  context,
) async {
  String? selectedDirectory = await FilePicker.platform.getDirectoryPath();
  if (selectedDirectory != null) {
    await SecureStorage.writeValue(key: 'backup_path', value: selectedDirectory);
    if (context != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم تحديد مجلد النسخ الاحتياطي: $selectedDirectory'),
          backgroundColor: const Color(0xFF059669),
        ),
      );
    }
  }
}

Future<void> payDeptDialog(context, CustomerModel customer) async {
  return showDialog(
      context: context,
      builder: (context) {
        TextEditingController amountController = TextEditingController();
        var textKey = GlobalKey<FormState>();
        return BlocConsumer<CustomerCubit, CustomerStates>(
          builder: (context, state) => Form(
            key: textKey,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: SimpleDialog(
                title: const Text('المبلغ'),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: DefaultFormField(
                      validator: (p0) {
                        if (p0!.isEmpty) {
                          return 'this field should not empty';
                        }
                        return null;
                      },
                      controller: amountController,
                      labelText: 'المبلغ',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        DefaultButton(
                          onPressed: () async {
                            double amount = double.parse(amountController.text);
                            if (textKey.currentState!.validate()) {
                              CustomerCubit.get(context)
                                  .payDept(customer, amount);
                              amountController.clear();
                              if (context.mounted) {
                                Navigator.of(context).pop(false);
                              }
                            }
                          },
                          textBtn: 'حفظ',
                        ),
                        DefaultButton(
                          onPressed: () {
                            amountController.clear();
                            Navigator.of(context).pop(false);
                          },
                          textBtn: 'الغاء',
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
          listener: (context, state) {},
        );
      });
}

Future<void> addAmountToCompany(context, CompanyModel company) async {
  return showDialog(
      context: context,
      builder: (context) {
        TextEditingController amountController = TextEditingController();
        var textKey = GlobalKey<FormState>();
        return BlocConsumer<PurchasesCubit, PurchaseStates>(
          builder: (context, state) => Form(
            key: textKey,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: SimpleDialog(
                title: const Text('المبلغ'),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: DefaultFormField(
                      validator: (p0) {
                        if (p0!.isEmpty) {
                          return 'this field should not empty';
                        }
                        return null;
                      },
                      controller: amountController,
                      labelText: 'المبلغ',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        DefaultButton(
                          onPressed: () async {
                            double amount = double.parse(amountController.text);
                            if (textKey.currentState!.validate()) {
                              PurchasesCubit.get(context)
                                  .addAmountToCompany(company, amount);
                              amountController.clear();
                              if (context.mounted) {
                                Navigator.of(context).pop(false);
                              }
                            }
                          },
                          textBtn: 'حفظ',
                        ),
                        DefaultButton(
                          onPressed: () {
                            amountController.clear();
                            Navigator.of(context).pop(false);
                          },
                          textBtn: 'الغاء',
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
          listener: (context, state) {},
        );
      });
}

Future<void> addPayment(
  context,
) async {
  return showDialog(
      context: context,
      builder: (context) {
        TextEditingController amountController = TextEditingController();
        TextEditingController desController = TextEditingController();
        var textKey = GlobalKey<FormState>();
        return BlocConsumer<PaymentCubit, PaymentStates>(
          builder: (context, state) => Form(
            key: textKey,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: SimpleDialog(
                title: const Text('مدفوعات'),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: DefaultFormField(
                      validator: (p0) {
                        if (p0!.isEmpty) {
                          return 'this field should not empty';
                        }
                        return null;
                      },
                      controller: amountController,
                      labelText: 'المبلغ',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: DefaultFormField(
                      validator: (p0) {
                        if (p0!.isEmpty) {
                          return 'this field should not empty';
                        }
                        return null;
                      },
                      controller: desController,
                      labelText: 'الوصف',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        DefaultButton(
                          onPressed: () async {
                            double amount = double.parse(amountController.text);
                            if (textKey.currentState!.validate()) {
                              PaymentCubit.get(context).addPayment(
                                PaymentModel(
                                  amount: amount,
                                  dateAndTime: DateTime.now().toString(),
                                  description: desController.text,
                                  userName: currentUserName,
                                ),
                              );
                              desController.clear();
                              amountController.clear();
                              if (context.mounted) {
                                Navigator.of(context).pop(false);
                              }
                            }
                          },
                          textBtn: 'حفظ',
                        ),
                        DefaultButton(
                          onPressed: () {
                            amountController.clear();
                            Navigator.of(context).pop(false);
                          },
                          textBtn: 'الغاء',
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
          listener: (context, state) {},
        );
      });
}

Future<void> addCompany(
  context,
) async {
  return showDialog(
      context: context,
      builder: (context) {
        TextEditingController nameController = TextEditingController();
        var textKey = GlobalKey<FormState>();
        return BlocConsumer<PurchasesCubit, PurchaseStates>(
          listener: (context, state) {},
          builder: (context, state) => Form(
              key: textKey,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: SimpleDialog(
                  title: const Text('ادخل اسم الشركة'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: DefaultFormField(
                        validator: (p0) {
                          if (p0!.isEmpty) {
                            return 'this field should not empty';
                          }
                          return null;
                        },
                        controller: nameController,
                        labelText: 'اسم الشركة',
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          DefaultButton(
                            onPressed: () async {
                              if (textKey.currentState!.validate()) {
                                PurchaseLocalDataSources
                                    purchasesLocalDataSource =
                                    PurchaseLocalDataSourceImplementation();
                                if (context.mounted) {
                                  purchasesLocalDataSource
                                      .addNewCompany(nameController.text);
                                  PurchasesCubit.get(context).getCompanies();
                                  Navigator.of(context).pop(false);
                                }
                              }
                            },
                            textBtn: 'حفظ',
                          ),
                          DefaultButton(
                            onPressed: () {
                              nameController.clear();
                              Navigator.of(context).pop(false);
                            },
                            textBtn: 'الغاء',
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              )),
        );
      });
}

Future<bool?> closeAppDialog(BuildContext context) {
  return showDialog(
      context: context,
      builder: (context) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: Text(
                'نسخة احتياطية!!',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium!
                    .copyWith(color: Colors.black),
              ),
              content: Text(
                "هل تريد حفظ نسخة احتياطية؟",
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium!
                    .copyWith(color: Colors.black),
              ),
              actions: [
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: .2),
                          borderRadius: BorderRadius.circular(10)),
                      child: TextButton(
                        child: const Text('لا'),
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      child: const Text('نعم'),
                      onPressed: () {
                        Navigator.of(context).pop(true);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ));
}

double parseDouble(dynamic val, [double defaultValue = 0.0]) {
  if (val == null) return defaultValue;
  final str = val.toString().replaceAll(',', '.').trim();
  return double.tryParse(str) ?? defaultValue;
}

double roundToUsablePrice(double price) {
  final step = (minimumPrice != null && minimumPrice! > 0) ? minimumPrice! : 500.0;
  if (price <= 0) return 0;
  double remainder = price % step;
  if (remainder == 0) return price;
  if (remainder < step / 2) {
    return price - remainder;
  } else {
    return price + (step - remainder);
  }
}

double splitFun(double num) {
  num *= 100;
  num = num.roundToDouble();
  num /= 100;
  return num;
}

Future<void> storeCacheProduct(int id) async {
  final jsonString = await SecureStorage.readValue('cashed_products');
  if (jsonString != null) {
    List decodeJsonData = jsonDecode(jsonString);
    List<int> productIds = decodeJsonData
        .map<int>(
          (jsonId) => jsonId,
        )
        .toList();
    if (!productIds.contains(id)) {
      productIds.add(id);
    }
    await SecureStorage.writeValue(
        key: 'cashed_products', value: jsonEncode(productIds));
  } else {
    await SecureStorage.writeValue(
        key: 'cashed_products', value: jsonEncode([id]));
  }
}

Future<List<int>?> getCacheProducts() async {
  final jsonString = await SecureStorage.readValue('cashed_products');
  if (jsonString != null) {
    List decodeJsonData = jsonDecode(jsonString);
    List<int> productIds = decodeJsonData
        .map<int>(
          (jsonId) => jsonId,
        )
        .toList();
    return productIds;
  }
  return null;
}

Future<void> removeCacheProducts(int id) async {
  final jsonString = await SecureStorage.readValue('cashed_products');
  if (jsonString != null) {
    List decodeJsonData = jsonDecode(jsonString);
    List<int> productIds = decodeJsonData
        .map<int>(
          (jsonId) => jsonId,
        )
        .toList();
    productIds.remove(id);
    await SecureStorage.writeValue(
        key: 'cashed_products', value: jsonEncode(productIds));
  }
}
