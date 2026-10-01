import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/cubit/states.dart';
import 'package:market/global/widgets/default_button.dart';

import '../widgets/barren_quantities_product_widget.dart';

class Barren extends StatelessWidget {
  const Barren({super.key, required this.nodes});

  static List<BarrenModel> barrenProducts = [];
  final List<FocusNode> nodes;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<ProductsCubit, ProductsStates>(
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: const Text('جرد الكميات والمواد بالمخزون',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Info Header Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.amber.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.fact_check, color: Colors.amber.shade900),
                      const SizedBox(width: 8),
                      Text(
                        'جرد المخزون: أدخل الكمية الفعلية للمادة وستقوم المنظومة بتحديث الفروقات تلقائياً (${barrenProducts.length} صنف)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.amber.shade900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Table Header
                Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('اسم المنتج',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('الكمية المسجلة بالفواتير',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('الكمية الفعلية الجديدة',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Barren Product List
                Expanded(
                  child: barrenProducts.isEmpty
                      ? const Center(child: Text('لا يوجد مواد للجرد'))
                      : ListView.separated(
                          itemBuilder: (context, index) {
                            return BarrenQuantitiesProductWidget(
                              focusNode: nodes[index],
                              barrenModel: barrenProducts[index],
                              nextFocus: () {
                                if (index < barrenProducts.length - 1) {
                                  WidgetsBinding.instance
                                      .addPostFrameCallback((_) {
                                    nodes[index + 1].requestFocus();
                                  });
                                }
                              },
                            );
                          },
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 4),
                          itemCount: barrenProducts.length,
                        ),
                ),
                const SizedBox(height: 12),

                DefaultButton(
                  color: Colors.deepPurple,
                  onPressed: () {
                    Navigator.of(context).pop(false);
                  },
                  textBtn: 'تأكيد وإكتمال عملية الجرد',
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

class BarrenModel {
  bool isEqual;
  bool isUnAvailable;
  bool isEdited;
  ProductModel productModel;

  BarrenModel({
    required this.productModel,
    required this.isEqual,
    required this.isUnAvailable,
    required this.isEdited,
  });
}
