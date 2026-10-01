import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/cubit/states.dart';

import '../widgets/product_widget.dart';

class WrongQuantityProducts extends StatelessWidget {
  const WrongQuantityProducts({super.key});

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.sizeOf(context).width;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<ProductsCubit, ProductsStates>(
        builder: (context, state) {
          final wrongProducts =
              ProductsCubit.get(context).wrongQuantityProducts ?? [];

          return Scaffold(
            appBar: AppBar(
              title: const Text('سجل الكميات الخطأ والسالبة',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            body: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  // Warning Header Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning, color: Colors.red),
                        const SizedBox(width: 8),
                        Text(
                          'تنبيه: يوجد ${wrongProducts.length} صنف بكميات غير صحيحة أو سالبة بالمخزون',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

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
                        const Text('الكمية',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Products List
                  Expanded(
                    child: wrongProducts.isEmpty
                        ? const Center(
                            child: Text('لا يوجد منتجات بكميات خاطئة حالياً'))
                        : ListView.separated(
                            itemBuilder: (context, index) => ProductWidget(
                              productModel: wrongProducts[index],
                            ),
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 4),
                            itemCount: wrongProducts.length,
                          ),
                  ),
                ],
              ),
            ),
          );
        },
        listener: (context, state) {},
      ),
    );
  }
}
