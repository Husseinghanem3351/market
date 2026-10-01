import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/cubit/states.dart';
import 'package:market/features/purchase/presentation/cubit/cubit.dart';
import 'package:market/features/purchase/presentation/cubit/states.dart';
import 'package:market/features/purchase/presentation/screens/add_purchases_screen.dart';
import 'package:market/features/purchase/presentation/widgets/purchase_product_widget.dart';
import 'package:market/features/purchase/presentation/widgets/select_purchases_company.dart';
import 'package:market/global/global_methods.dart';
import 'package:market/global/widgets/default_button.dart';
import 'package:market/global/widgets/default_text_form_field.dart';

class AddExistingProduct extends StatelessWidget {
  const AddExistingProduct({super.key});

  static TextEditingController searchController = TextEditingController();
  static TextEditingController payingController = TextEditingController();
  static TextEditingController noteController = TextEditingController();
  static TextEditingController searchControllerBarcode =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.sizeOf(context).width;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<PurchasesCubit, PurchaseStates>(
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: const Text('إضافة منتج موجود لمشتريات الشركة',
                style: TextStyle(fontWeight: FontWeight.bold)),
            leading: IconButton(
                onPressed: () {
                  Navigator.of(context).pop(true);
                },
                icon: const Icon(Icons.arrow_back)),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: DefaultButton(
                  color: Colors.indigo,
                  onPressed: () {
                    PurchasesCubit.get(context).changeToPurchasesInvoiceState();
                  },
                  textBtn: 'إضافة فاتورة شراء',
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: DefaultButton(
                  color: Colors.deepPurple,
                  onPressed: () {
                    navigateTo(context, const AddPurchasesScreen());
                  },
                  textBtn: 'إضافة منتج جديد',
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: SizedBox(
                  width: width / 4,
                  child: DefaultFormField(
                    autoFocus: true,
                    controller: searchController,
                    hintText: 'بحث باسم المنتج...',
                    onChanged: (p0) {
                      ProductsCubit.get(context)
                          .searchProductByName(searchController.text);
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: SizedBox(
                  width: width / 4,
                  child: DefaultFormField(
                    controller: searchControllerBarcode,
                    hintText: 'مسح أو إدخال باركود...',
                    onFieldSubmitted: (p0) {
                      ProductsCubit.get(context).searchProduct(
                        searchControllerBarcode.text,
                        context,
                      );
                      searchControllerBarcode.clear();
                    },
                  ),
                ),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(children: [
              if (PurchasesCubit.get(context).invoiceState)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.teal.shade50,
                    border: Border.all(color: Colors.teal.shade200),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.shopping_bag, color: Colors.teal),
                          const SizedBox(width: 8),
                          Text(
                            'فاتورة المشتريات الحالية: ${PurchasesCubit.get(context).purchasesInvoice.length} منتج',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.teal,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'إجمالي الفاتورة: ${PurchasesCubit.get(context).invoiceAmount ?? 0} ل.س',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Colors.teal.shade900,
                        ),
                      ),
                    ],
                  ),
                ),

              // Header Row
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey.shade200,
                ),
                child: Row(
                  children: [
                    SizedBox(
                        width: width / 2,
                        child: const Text('المنتج',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    SizedBox(
                        width: width / 5,
                        child: const Text('سعر البيع',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    SizedBox(
                        width: width / 5,
                        child: const Text('سعر الشراء',
                            style: TextStyle(fontWeight: FontWeight.bold))),
                    const Spacer(),
                    const Text('الكمية الحالية',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Products List
              Expanded(
                child: BlocConsumer<ProductsCubit, ProductsStates>(
                  listener: (context, state) {},
                  builder: (context, state) {
                    final products = ProductsCubit.get(context).products ?? [];
                    return ListView.separated(
                      itemBuilder: (context, index) => PurchaseProductWidget(
                        productModel: products[index],
                      ),
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 4),
                      itemCount: products.length,
                    );
                  },
                ),
              ),

              if (PurchasesCubit.get(context).invoiceState) ...[
                const SizedBox(height: 12),
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const SelectPurchasesCompany(),
                            SizedBox(
                              width: 220,
                              child: DefaultFormField(
                                controller: payingController,
                                hintText: 'الدفعة المسددة للشركة (ل.س)...',
                              ),
                            ),
                            SizedBox(
                              width: 220,
                              child: DefaultFormField(
                                controller: noteController,
                                hintText: 'ملاحظة على الفاتورة...',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            DefaultButton(
                              color: Colors.grey.shade700,
                              onPressed: () {
                                addCompany(context);
                              },
                              textBtn: 'إضافة شركة موردة جديدة',
                            ),
                            const SizedBox(width: 16),
                            DefaultButton(
                              color: Colors.teal.shade700,
                              onPressed: () {
                                PurchasesCubit.get(context).addPurchasesInvoice(
                                  context,
                                  note: noteController.text,
                                  price: PurchasesCubit.get(context)
                                          .invoiceAmount ??
                                      0,
                                  companyId: PurchasesCubit.get(context)
                                      .currentCompany
                                      ?.id,
                                  payingAmount:
                                      parseDouble(payingController.text),
                                );
                              },
                              textBtn: 'حفظ وإضافة فاتورة الشراء',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ]),
          ),
        ),
        listener: (context, state) {},
      ),
    );
  }
}
