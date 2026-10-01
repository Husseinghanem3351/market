import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/cubit/states.dart';
import 'package:market/features/products/presentation/widgets/required_product_widget.dart';

class RequiredQuantityProducts extends StatelessWidget {
  const RequiredQuantityProducts({super.key, required this.products});

  final List<ProductModel> products;

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.sizeOf(context).width;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<ProductsCubit, ProductsStates>(
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: const Text('المنتجات المطلوبة لإعادة الطلب والشراء',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          body: Padding(
            padding: const EdgeInsets.all(12.0),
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
                      Icon(Icons.add_shopping_cart, color: Colors.amber.shade900),
                      const SizedBox(width: 8),
                      Text(
                        'قائمة بالمواد التي وصلت إلى الحد الأدنى للطلب (${products.length} صنف)',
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
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.blueGrey.shade50,
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                          width: (width - 16) / 8,
                          child: const Text('المنتج',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      SizedBox(
                          width: (width - 16) / 9,
                          child: const Text('سعر البيع',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      SizedBox(
                          width: (width - 16) / 9,
                          child: const Text('سعر الشراء',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      SizedBox(
                          width: (width - 16) / 9,
                          child: const Text('بيع بالدولار',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      SizedBox(
                          width: (width - 16) / 9,
                          child: const Text('شراء بالدولار',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      SizedBox(
                          width: (width - 16) / 9,
                          child: const Text('كمية الطرد',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      SizedBox(
                          width: (width - 16) / 9,
                          child: const Text('سعر الطرد',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                      SizedBox(
                          width: (width - 16) / 9,
                          child: const Text('الكمية',
                              style: TextStyle(fontWeight: FontWeight.bold))),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Products List
                Expanded(
                  child: products.isEmpty
                      ? const Center(
                          child: Text('لا يوجد مواد بانتظار الشراء'))
                      : ListView.separated(
                          itemBuilder: (context, index) => RequiredProductWidget(
                            productModel: products[index],
                          ),
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 4),
                          itemCount: products.length,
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
