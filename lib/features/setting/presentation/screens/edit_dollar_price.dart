import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/cubit/states.dart';
import 'package:market/features/setting/presentation/widgets/edit_product_price_widget.dart';
import 'package:market/global/widgets/default_button.dart';
import 'package:market/global/widgets/default_text_form_field.dart';

import '../widgets/save_check_prices_button_with_dollar.dart';

class EditDollarPrice extends StatelessWidget {
  const EditDollarPrice({super.key});

  static bool isChange = false;
  static List<ProductModel> editingProducts = [];
  static double newDollarPrice = 0;
  static TextEditingController dollarController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductsCubit, ProductsStates>(
      builder: (context, state) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('تعديل الأسعار حسب سعر صرف الدولار',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Input Card
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: DefaultFormField(
                            formatters: [FilteringTextInputFormatter.digitsOnly],
                            controller: dollarController,
                            hintText: 'أدخل سعر صرف الدولار الجديد بالليرة...',
                          ),
                        ),
                        const SizedBox(width: 16),
                        const SaveCheckPricesButtonWithDollar(),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Table Header
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade100),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('المنتج',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('سعر الشراء الجديد',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('سعر البيع الجديد',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('سعر الشراء بالدولار',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('سعر البيع بالدولار',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Preview List & Save Button
                if (isChange) ...[
                  Expanded(
                    child: ListView.separated(
                      itemBuilder: (context, index) {
                        return EditProductPriceWidget(
                          productModel: editingProducts[index],
                        );
                      },
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 4),
                      itemCount: editingProducts.length,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DefaultButton(
                    color: Colors.red.shade700,
                    onPressed: () {
                      ProductsCubit.get(context).editProductsDollarPrice(
                        context,
                        products: editingProducts,
                      );
                    },
                    textBtn: 'تأكيد وحفظ التغييرات النهائية',
                  ),
                ] else
                  const Expanded(
                    child: Center(
                      child: Text(
                          'أدخل سعر صرف الدولار الجديد وانقر على "معاينة" لمشاهدة التعديلات'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      listener: (context, state) {},
    );
  }
}
