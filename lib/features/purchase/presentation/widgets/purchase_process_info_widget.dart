import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../global/widgets/default_button.dart';
import '../../../../global/widgets/default_text_form_field.dart';
import '../../../products/data/models/product_model.dart';
import '../../../products/presentation/cubit/cubit.dart';
import '../cubit/cubit.dart';
import '../screens/add_purchases_screen.dart';

class PurchaseProcessInfoWidget extends StatelessWidget {
  const PurchaseProcessInfoWidget({super.key, this.productModel});

  final ProductModel? productModel;
  static TextEditingController sellingPriceController = TextEditingController();
  static TextEditingController barcodeController = TextEditingController();
  static TextEditingController buyingPriceController = TextEditingController();
  static TextEditingController buyingPriceDollarController = TextEditingController();
  static int? categoryId;
  static TextEditingController quantityController = TextEditingController();
  static TextEditingController categoryNameController = TextEditingController();
  static TextEditingController productNameController = TextEditingController();
  static TextEditingController dollarPriceController = TextEditingController();
  static TextEditingController packageController = TextEditingController();
  static TextEditingController packagePriceController = TextEditingController();
  static FocusNode focusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        child: Column(
          children: [
            // 1. Category & Product Info Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.inventory_2, color: Colors.blue),
                        SizedBox(width: 8),
                        Text(
                          'معلومات الصنف والمنتج',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 8),
                    DropdownMenu(
                      width: double.infinity,
                      menuHeight: 300,
                      hintText: 'اختر الصنف',
                      initialSelection: productModel?.categoryId,
                      dropdownMenuEntries: List.generate(
                        ProductsCubit.get(context).categories?.length ?? 0,
                        (index) => DropdownMenuEntry(
                          value: ProductsCubit.get(context).categories![index].id,
                          label: ProductsCubit.get(context).categories![index].name,
                        ),
                      ),
                      onSelected: (value) {
                        categoryId = value;
                      },
                      controller: categoryNameController,
                    ),
                    const SizedBox(height: 12),
                    DefaultFormField(
                      validator: (p0) =>
                          p0!.isEmpty ? 'يرجى كتابة اسم المنتج' : null,
                      controller: productNameController,
                      hintText: 'اسم المنتج',
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DefaultFormField(
                            textInputAction: TextInputAction.next,
                            autoFocus: true,
                            controller: barcodeController,
                            hintText: 'أضف باركود الحبة/الطرد',
                            onFieldSubmitted: (p0) async {
                              if (p0.isNotEmpty) {
                                bool check = await PurchasesCubit.get(context)
                                    .addBarcode(barcodeController.text, context);
                                if (check) {
                                  focusNode.requestFocus();
                                  barcodeController.clear();
                                }
                              }
                            },
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle,
                              color: Colors.blue, size: 30),
                          onPressed: () async {
                            if (barcodeController.text.isNotEmpty) {
                              bool check = await PurchasesCubit.get(context)
                                  .addBarcode(barcodeController.text, context);
                              if (check) {
                                focusNode.requestFocus();
                                barcodeController.clear();
                              }
                            }
                          },
                        )
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 2. Pricing & Quantity Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.shopping_cart, color: Colors.green),
                        SizedBox(width: 8),
                        Text(
                          'كميات وأسعار المشتريات',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 8),
                    DefaultFormField(
                      focusNode: focusNode,
                      validator: (p0) =>
                          p0!.isEmpty ? 'يرجى إدخال الكمية المشتراة' : null,
                      formatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
                      ],
                      controller: quantityController,
                      hintText: 'الكمية المشتراة',
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DefaultFormField(
                            validator: (p0) =>
                                p0!.isEmpty ? 'إجباري' : null,
                            controller: buyingPriceController,
                            hintText: 'سعر الشراء (ل.س)',
                            formatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d*\.?\d*'))
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DefaultFormField(
                            validator: (p0) =>
                                p0!.isEmpty ? 'إجباري' : null,
                            controller: sellingPriceController,
                            hintText: 'سعر المبيع (ل.س)',
                            formatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d*\.?\d*'))
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DefaultFormField(
                            controller: buyingPriceDollarController,
                            hintText: 'سعر الشراء',
                            formatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d*\.?\d*'))
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DefaultFormField(
                            controller: dollarPriceController,
                            hintText: 'سعر المبيع',
                            formatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d*\.?\d*'))
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 3. Packaging Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.all_inbox, color: Colors.orange),
                        SizedBox(width: 8),
                        Text(
                          'تفاصيل الطرد (اختياري)',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: DefaultFormField(
                            controller: packageController,
                            hintText: 'كمية الطرد',
                            formatters: [FilteringTextInputFormatter.digitsOnly],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DefaultFormField(
                            controller: packagePriceController,
                            hintText: 'سعر الطرد',
                            formatters: [FilteringTextInputFormatter.digitsOnly],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: DefaultButton(
                color: Colors.green,
                onPressed: () async {
                  if (AddPurchasesScreen.formKey.currentState!.validate()) {
                    bool validateName = productModel?.id != null
                        ? true
                        : await PurchasesCubit.get(context)
                            .checkName(productNameController.text, context);
                    if (validateName && context.mounted) {
                      PurchasesCubit.get(context).addPurchase(
                        productModel?.id,
                        context,
                        categoryId,
                      );
                    }
                  }
                },
                textBtn: 'إضافة العملية إلى الفاتورة',
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
