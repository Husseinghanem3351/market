import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/cubit/states.dart';
import 'package:market/global/global_methods.dart';
import 'package:market/global/use_cases.dart';
import 'package:market/global/widgets/default_button.dart';
import 'package:market/global/widgets/default_text_form_field.dart';

class EditProduct extends StatefulWidget {
  const EditProduct({super.key, required this.productModel});

  final ProductModel productModel;

  @override
  State<EditProduct> createState() => _EditProductState();
}

class _EditProductState extends State<EditProduct> {
  late final TextEditingController sellingPriceController;
  late final TextEditingController buyingPriceController;
  late final TextEditingController quantityController;
  late final TextEditingController productNameController;
  late final TextEditingController dollarPriceController;
  late final TextEditingController buyingDollarPriceController;
  late final TextEditingController packageController;
  late final TextEditingController packagePriceController;
  final TextEditingController barcodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    productNameController = TextEditingController(text: widget.productModel.name);
    buyingPriceController =
        TextEditingController(text: widget.productModel.buyingPrice.toString());
    sellingPriceController =
        TextEditingController(text: widget.productModel.sellingPrice.toString());
    quantityController =
        TextEditingController(text: widget.productModel.quantity.toString());
    packagePriceController = TextEditingController(
        text: widget.productModel.packagePrice?.toString() ?? '');
    dollarPriceController = TextEditingController(
        text: widget.productModel.dollarPrice?.toString() ?? '');
    buyingDollarPriceController = TextEditingController(
        text: widget.productModel.buyingDollarPrice?.toString() ?? '');
    packageController = TextEditingController(
        text: widget.productModel.packageQuantity?.toString() ?? '');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ProductsCubit.get(context).initTierPrices(widget.productModel.tierPrices);
    });
  }

  @override
  void dispose() {
    sellingPriceController.dispose();
    buyingPriceController.dispose();
    quantityController.dispose();
    productNameController.dispose();
    dollarPriceController.dispose();
    buyingDollarPriceController.dispose();
    packageController.dispose();
    packagePriceController.dispose();
    barcodeController.dispose();
    super.dispose();
  }

  void _showAddTierDialog(BuildContext context) {
    final qtyController = TextEditingController();
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.layers, color: Colors.blue),
              SizedBox(width: 8),
              Text('إضافة شريحة كمية جديد'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DefaultFormField(
                controller: qtyController,
                labelText: 'الكمية (مثلاً: 2)',
                textInputType: TextInputType.number,
                formatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
                ],
              ),
              const SizedBox(height: 12),
              DefaultFormField(
                controller: priceController,
                labelText: 'السعر الإجمالي لهذه الكمية (مثلاً: 3000)',
                textInputType: TextInputType.number,
                formatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            DefaultButton(
              onPressed: () {
                final double? q = double.tryParse(qtyController.text);
                final double? p = double.tryParse(priceController.text);
                if (q != null && p != null && q > 0) {
                  ProductsCubit.get(context).addTierPrice(q, p);
                  Navigator.pop(ctx);
                }
              },
              textBtn: 'إضافة',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final FocusNode barcodeFocusNode = FocusNode();
    return BlocConsumer<ProductsCubit, ProductsStates>(
      listener: (context, state) {},
      builder: (context, state) {
        final cubit = ProductsCubit.get(context);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            appBar: AppBar(
              title: Text('تعديل المنتج: ${widget.productModel.name}'),
              actions: [
                IconButton(
                  tooltip: 'حذف المنتج',
                  icon: const Icon(Icons.delete_forever, color: Colors.red),
                  onPressed: () async {
                    final insure = await insureDialog(
                        context, 'هل أنت أأكد من حذف هذا المنتج نهائياً؟');
                    if (insure == true && context.mounted) {
                      cubit.deleteProduct(widget.productModel.id!, context);
                      Navigator.pop(context);
                    }
                  },
                ),
                const SizedBox(width: 16),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Form Left Main Panel
                  Expanded(
                    flex: 3,
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          // 1. Basic Product Info Card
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
                                        'بيانات المنتج الأساسية',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16),
                                      ),
                                    ],
                                  ),
                                  const Divider(),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: DefaultFormField(
                                          controller: productNameController,
                                          labelText: 'اسم المنتج',
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: DefaultFormField(
                                          controller: quantityController,
                                          labelText: 'الكمية بالحساب الحالي',
                                          readOnly: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // 2. Pricing Card
                          Card(
                            elevation: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(Icons.monetization_on,
                                          color: Colors.green),
                                      SizedBox(width: 8),
                                      Text(
                                        'التسعير المحلي والدولار',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16),
                                      ),
                                    ],
                                  ),
                                  const Divider(),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: DefaultFormField(
                                          formatters: [
                                            FilteringTextInputFormatter.digitsOnly
                                          ],
                                          controller: buyingPriceController,
                                          labelText: 'سعر الشراء (ل.س)',
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: DefaultFormField(
                                          formatters: [
                                            FilteringTextInputFormatter.digitsOnly
                                          ],
                                          controller: sellingPriceController,
                                          labelText: 'سعر البيع (ل.س)',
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
                                          labelText: 'سعر الشراء',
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
                                          labelText: 'سعر البيع',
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
                                      Icon(Icons.all_inbox,
                                          color: Colors.orange),
                                      SizedBox(width: 8),
                                      Text(
                                        'إدارة العبوات والطرود',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16),
                                      ),
                                    ],
                                  ),
                                  const Divider(),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: DefaultFormField(
                                          formatters: [
                                            FilteringTextInputFormatter.digitsOnly
                                          ],
                                          controller: packageController,
                                          labelText: 'عدد القطع في الطرد',
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: DefaultFormField(
                                          formatters: [
                                            FilteringTextInputFormatter.digitsOnly
                                          ],
                                          controller: packagePriceController,
                                          labelText: 'سعر الطرد الكامل (ل.س)',
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // 4. Tiered Pricing Card
                          Card(
                            elevation: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Row(
                                        children: [
                                          Icon(Icons.stacked_bar_chart,
                                              color: Colors.purple),
                                          SizedBox(width: 8),
                                          Text(
                                            'أسعار شرائح الكميات (Tiered Pricing)',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ],
                                      ),
                                      ElevatedButton.icon(
                                        onPressed: () =>
                                            _showAddTierDialog(context),
                                        icon: const Icon(Icons.add, size: 18),
                                        label: const Text('إضافة شريحة'),
                                      ),
                                    ],
                                  ),
                                  const Divider(),
                                  if (cubit.currentTierPrices.isEmpty)
                                    const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 12.0),
                                      child: Center(
                                        child: Text(
                                          'لا توجد شرائح كمية مضافة لهذا المنتج',
                                          style: TextStyle(color: Colors.grey),
                                        ),
                                      ),
                                    )
                                  else
                                    ListView.separated(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: cubit.currentTierPrices.length,
                                      separatorBuilder: (_, __) =>
                                          const Divider(height: 1),
                                      itemBuilder: (context, index) {
                                        final tier =
                                            cubit.currentTierPrices[index];
                                        return ListTile(
                                          leading: CircleAvatar(
                                            backgroundColor:
                                                Colors.purple.shade50,
                                            child: Text('${index + 1}'),
                                          ),
                                          title: Text(
                                              'عند شراء ${tier.quantity} قطعة -> السعر الإجمالي: ${tier.price} ل.س'),
                                          subtitle: Text(
                                              'سعر القطعة بالشريحة: ${(tier.price / tier.quantity).toStringAsFixed(1)} ل.س'),
                                          trailing: IconButton(
                                            icon: const Icon(Icons.delete,
                                                color: Colors.red),
                                            onPressed: () =>
                                                cubit.removeTierPrice(index),
                                          ),
                                        );
                                      },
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
                              onPressed: () async {
                                final oldValues = 'الاسم: ${widget.productModel.name}، سعر البيع: ${widget.productModel.sellingPrice}، سعر الشراء: ${widget.productModel.buyingPrice}، الكمية: ${widget.productModel.quantity}، سعر الدولار: ${widget.productModel.dollarPrice}، الطرد: ${widget.productModel.packageQuantity} بسعر ${widget.productModel.packagePrice}';
                                final reasonController = TextEditingController();
                                final reason = await showDialog<String>(
                                  context: context,
                                  builder: (dialogContext) => AlertDialog(
                                    title: const Text('سبب تعديل المنتج'),
                                    content: TextField(controller: reasonController, autofocus: true, decoration: const InputDecoration(labelText: 'سبب التعديل')),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
                                      FilledButton(onPressed: () => Navigator.pop(dialogContext, reasonController.text.trim()), child: const Text('متابعة')),
                                    ],
                                  ),
                                );
                                if (reason == null || reason.isEmpty || !context.mounted) return;
                                final newValues = 'الاسم: ${productNameController.text}، سعر البيع: ${sellingPriceController.text}، سعر الشراء: ${buyingPriceController.text}، الكمية: ${quantityController.text}، سعر الدولار: ${dollarPriceController.text}، الطرد: ${packageController.text} بسعر ${packagePriceController.text}';
                                await SystemLogsUseCases.add(
                                  'EDIT_PRODUCT',
                                  'المنتج: ${widget.productModel.name}، السبب: $reason، قبل: $oldValues، بعد: $newValues',
                                );
                                if (!context.mounted) return;
                                widget.productModel.barcodes = cubit.barcodes;
                                widget.productModel.sellingPrice =
                                    parseDouble(sellingPriceController.text);
                                widget.productModel.buyingPrice =
                                    parseDouble(buyingPriceController.text);
                                widget.productModel.quantity =
                                    parseDouble(quantityController.text);
                                widget.productModel.dollarPrice =
                                    dollarPriceController.text.isNotEmpty
                                        ? parseDouble(dollarPriceController.text)
                                        : null;
                                widget.productModel.buyingDollarPrice =
                                    buyingDollarPriceController.text.isNotEmpty
                                        ? parseDouble(buyingDollarPriceController.text)
                                        : null;
                                widget.productModel.name =
                                    productNameController.text;
                                widget.productModel.packagePrice =
                                    packagePriceController.text.isNotEmpty
                                        ? parseDouble(packagePriceController.text)
                                        : null;
                                widget.productModel.packageQuantity =
                                    int.tryParse(packageController.text);
                                widget.productModel.tierPrices =
                                    cubit.currentTierPrices;

                                cubit.editProduct(
                                  widget.productModel,
                                  context,
                                );
                                Navigator.pop(context);
                              },
                              textBtn: 'حفظ التعديل',
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Right Barcode Management Panel
                  Expanded(
                    flex: 1,
                    child: Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.qr_code_scanner,
                                    color: Colors.blue),
                                SizedBox(width: 8),
                                Text(
                                  'الباركودات المرتبطة',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ],
                            ),
                            const Divider(),
                            Row(
                              children: [
                                Expanded(
                                  child: DefaultFormField(
                                    focusNode: barcodeFocusNode,
                                    controller: barcodeController,
                                    hintText: 'مسح أو كتابة باركود',
                                    onFieldSubmitted: (val) async {
                                      if (val.trim().isNotEmpty) {
                                        bool check = await cubit.addBarcode(
                                            val.trim(), context);
                                        if (check) {
                                          barcodeController.clear();
                                          barcodeFocusNode.requestFocus();
                                        }
                                      }
                                    },
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add_circle,
                                      color: Colors.blue, size: 30),
                                  onPressed: () async {
                                    if (barcodeController.text
                                        .trim()
                                        .isNotEmpty) {
                                      bool check = await cubit.addBarcode(
                                          barcodeController.text.trim(), context);
                                      if (check) {
                                        barcodeController.clear();
                                        barcodeFocusNode.requestFocus();
                                      }
                                    }
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child: cubit.barcodes.isEmpty
                                  ? const Center(
                                      child: Text(
                                        'لا يوجد باركود مضاف',
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    )
                                  : Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: List.generate(
                                        cubit.barcodes.length,
                                        (index) => Chip(
                                          avatar: const Icon(Icons.qr_code,
                                              size: 16),
                                          label: Text(cubit.barcodes[index]),
                                          deleteIcon: const Icon(Icons.close,
                                              size: 16, color: Colors.red),
                                          onDeleted: () =>
                                              cubit.removeBarcode(index),
                                        ),
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
