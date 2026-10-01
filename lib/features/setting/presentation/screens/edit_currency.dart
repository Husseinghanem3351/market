import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/setting/cubit/cubit.dart';
import 'package:market/features/setting/presentation/widgets/save_change_currency.dart';
import '../../../../global/widgets/default_button.dart';
import '../../../../global/widgets/default_text_form_field.dart';
import '../../../products/data/models/product_model.dart';
import '../../../products/presentation/cubit/cubit.dart';
import '../../../products/presentation/cubit/states.dart';
import '../widgets/edit_product_price_widget.dart';

class EditCurrency extends StatelessWidget {
  const EditCurrency({super.key});

  static bool isChange = false;
  static TextEditingController priceController = TextEditingController();
  static List<ProductModel> editingProducts = [];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<ProductsCubit, ProductsStates>(
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: const Text('تعديل قيمة العملة المالية والديون الشاملة',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Info Banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.purple.shade200),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.purple),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'تنبيه: تعديل قيمة العملة سيقوم بمضاعفة أو خفض كافة أسعار المنتجات، ديون الزبائن، ديون الشركات الموردة، والمصاريف بنفس النسبة المئوية.',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.purple),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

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
                            formatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d*\.?\d*')),
                            ],
                            controller: priceController,
                            labelText:
                                'أدخل قيمة العملة الجديدة (1 عملة جديدة يساوي...)',
                          ),
                        ),
                        const SizedBox(width: 16),
                        const SaveChangeCurrency(),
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
                    color: Colors.purple.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.purple.shade100),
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
                      double percentage =
                          1 / double.parse(priceController.text);
                      SettingCubit.get(context).editCurrency(percentage);
                      ProductsCubit.get(context).editProductsDollarPrice(
                        context,
                        products: editingProducts,
                      );
                    },
                    textBtn: 'تأكيد وحفظ التغييرات المالية النهائية',
                  ),
                ] else
                  const Expanded(
                    child: Center(
                      child: Text(
                          'أدخل قيمة العملة الجديدة وانقر على "معاينة" لمشاهدة التعديلات'),
                    ),
                  ),
              ],
            ),
          ),
        ),
        listener: (context, state) {},
      ),
    );
  }
}
