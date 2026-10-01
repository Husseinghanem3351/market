import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/cubit/states.dart';
import 'package:market/global/global_methods.dart';
import 'package:market/global/widgets/default_button.dart';
import 'package:market/global/widgets/default_text_form_field.dart';

class UpdateProduct extends StatelessWidget {
  const UpdateProduct({super.key});

  static TextEditingController sellingPriceController = TextEditingController();
  static TextEditingController buyingPriceController = TextEditingController();
  static TextEditingController quantityController = TextEditingController();
  static TextEditingController productNameController = TextEditingController();
  static TextEditingController dollarPriceController = TextEditingController();
  static TextEditingController buyingDollarPriceController =
      TextEditingController();
  static TextEditingController packageController = TextEditingController();
  static TextEditingController packagePriceController = TextEditingController();
  static TextEditingController barcodeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductsCubit, ProductsStates>(
      listener: (context, state) {},
      builder: (context, state) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('تحديد بيانات ومواصفات المنتج المدمج الموحد',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              leading: IconButton(
                onPressed: () {
                  sellingPriceController.clear();
                  buyingPriceController.clear();
                  quantityController.clear();
                  productNameController.clear();
                  dollarPriceController.clear();
                  buyingDollarPriceController.clear();
                  packageController.clear();
                  packagePriceController.clear();
                  barcodeController.clear();
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.arrow_back),
              ),
            ),
            body: Center(
              child: SizedBox(
                width: 700,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      // Header Overview Card
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: Colors.deepOrange.shade100,
                                child: Icon(Icons.inventory_2,
                                    color: Colors.deepOrange.shade800),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('إعداد مواصفات المنتج الجديد الموحد',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16)),
                                    SizedBox(height: 2),
                                    Text(
                                      'أدخل الاسم والأسعار المطلوبة وسيقوم النظام تلقائياً بنقل وجمع الكميات والباركودات',
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.grey),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Section 1: Basic Information Card
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('المعلومات الأساسية والأسعار',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 14)),
                              const SizedBox(height: 12),
                              DefaultFormField(
                                controller: productNameController,
                                hintText: 'اسم المنتج الموحد الجديد...',
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: DefaultFormField(
                                      formatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp(r'[0-9.]'))
                                      ],
                                      controller: buyingPriceController,
                                      hintText: 'سعر الشراء الكلي (ل.س)...',
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: DefaultFormField(
                                      formatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp(r'[0-9.]'))
                                      ],
                                      controller: sellingPriceController,
                                      hintText: 'سعر البيع الكلي (ل.س)...',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Section 2: Package & Dollar Pricing Card
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('بيانات الطرد وأسعار الدولار',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 14)),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: DefaultFormField(
                                      formatters: [
                                        FilteringTextInputFormatter.digitsOnly
                                      ],
                                      controller: packageController,
                                      hintText: 'عدد القطع بالطرد...',
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: DefaultFormField(
                                      formatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp(r'[0-9.]'))
                                      ],
                                      controller: packagePriceController,
                                      hintText: 'سعر الطرد الكامل (ل.س)...',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: DefaultFormField(
                                      controller: buyingDollarPriceController,
                                      hintText: 'سعر الشراء بالدولار ',
                                      formatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp(r'[0-9.]'))
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: DefaultFormField(
                                      controller: dollarPriceController,
                                      hintText: 'سعر البيع بالدولار ',
                                      formatters: [
                                        FilteringTextInputFormatter.allow(
                                            RegExp(r'[0-9.]'))
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Save Button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: DefaultButton(
                          color: Colors.deepOrange.shade700,
                          onPressed: () {
                            if (productNameController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('يرجى كتابة اسم المنتج الموحد')),
                              );
                              return;
                            }
                            ProductsCubit.get(context).updateProducts(
                              context: context,
                              name: productNameController.text,
                              packagePrice: packagePriceController
                                      .text.isNotEmpty
                                  ? parseDouble(packagePriceController.text)
                                  : null,
                              dollarPrice: dollarPriceController.text.isNotEmpty
                                  ? parseDouble(dollarPriceController.text)
                                  : null,
                              packageQuantity:
                                  int.tryParse(packageController.text),
                              buyingPrice:
                                  parseDouble(buyingPriceController.text),
                              sellingPrice:
                                  parseDouble(sellingPriceController.text),
                              buyingDollarPrice: buyingDollarPriceController
                                      .text.isNotEmpty
                                  ? parseDouble(buyingDollarPriceController.text)
                                  : null,
                            );

                            quantityController.clear();
                            sellingPriceController.clear();
                            buyingPriceController.clear();
                            productNameController.clear();
                            dollarPriceController.clear();
                            buyingDollarPriceController.clear();
                            packageController.clear();
                            packagePriceController.clear();
                            barcodeController.clear();
                            ProductsCubit.get(context).searchProductByName('');
                          },
                          textBtn: 'تأكيد وإتمام دمج المنتجات',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
