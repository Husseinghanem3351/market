import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/cubit/states.dart';
import 'package:market/features/products/presentation/screens/wrong_quantity_products.dart';
import 'package:market/features/products/presentation/widgets/product_widget.dart';
import 'package:market/global/global_methods.dart';
import 'package:market/global/widgets/default_button.dart';
import 'package:market/global/widgets/default_text_form_field.dart';

class Products extends StatelessWidget {
  const Products({super.key});

  static TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.sizeOf(context).width;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<ProductsCubit, ProductsStates>(
        builder: (context, state) {
          final productsList = ProductsCubit.get(context).products ?? [];
          final int totalProducts = productsList.length;
          final double totalBuyingVal = productsList.fold(
              0.0, (sum, p) => sum + (p.buyingPrice * p.quantity));
          final double totalSellingVal = productsList.fold(
              0.0, (sum, p) => sum + (p.sellingPrice * p.quantity));
          final int outOfStockCount =
              productsList.where((p) => p.quantity <= 0).length;

          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                onPressed: () {
                  ProductsCubit.get(context).getProducts();
                  searchController.clear();
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.arrow_back),
              ),
              title: const Text('قائمة الكتالوج والمنتجات',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              actions: [
                DefaultButton(
                  color: Colors.orange.shade800,
                  onPressed: () async {
                    await ProductsCubit.get(context)
                        .getRequiredAndWrongQuantityProducts();
                    if (context.mounted) {
                      navigateTo(
                        context,
                        const WrongQuantityProducts(),
                      );
                    }
                  },
                  textBtn: 'الكميات الخطأ',
                ),
                DefaultButton(
                  color: Colors.indigo,
                  onPressed: () {
                    ProductsCubit.get(context).navigateToCategories(context);
                  },
                  textBtn: 'الأصناف والتصنيفات',
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: SizedBox(
                    width: width / 3,
                    child: DefaultFormField(
                      controller: searchController,
                      hintText: 'بحث باسم المنتج أو الباركود...',
                      onChanged: (p0) {
                        ProductsCubit.get(context)
                            .searchProductByName(searchController.text);
                      },
                    ),
                  ),
                ),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  // Inventory Summary KPI Banner
                  Row(
                    children: [
                      _buildInventoryKpiCard(
                        'إجمالي الأصناف',
                        '$totalProducts صنف',
                        Icons.inventory_2,
                        Colors.blue,
                      ),
                      const SizedBox(width: 8),
                      _buildInventoryKpiCard(
                        'قيمة البضاعة بالكلُفة',
                        '${totalBuyingVal.roundToDouble()} ل.س',
                        Icons.shopping_bag,
                        Colors.teal,
                      ),
                      const SizedBox(width: 8),
                      _buildInventoryKpiCard(
                        'قيمة البضاعة بالبيع',
                        '${totalSellingVal.roundToDouble()} ل.س',
                        Icons.monetization_on,
                        Colors.green,
                      ),
                      const SizedBox(width: 8),
                      _buildInventoryKpiCard(
                        'أصناف منفذة / سالبة',
                        '$outOfStockCount صنف',
                        Icons.warning_amber,
                        Colors.red,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Table Column Headers
                  Container(
                    padding:
                        const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.deepPurple.shade50,
                      border: Border.all(color: Colors.deepPurple.shade100),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                            width: (width - 16) / 9,
                            child: const Text('المنتج',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 13))),
                        SizedBox(
                            width: (width - 16) / 9,
                            child: const Text('سعر البيع',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 13))),
                        SizedBox(
                            width: (width - 16) / 9,
                            child: const Text('سعر الشراء',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 13))),
                        SizedBox(
                            width: (width - 16) / 9,
                            child: const Text('بيع بالدولار',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 13))),
                        SizedBox(
                            width: (width - 16) / 9,
                            child: const Text('شراء بالدولار',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 13))),
                        SizedBox(
                            width: (width - 16) / 9,
                            child: const Text('كمية الطرد',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 13))),
                        SizedBox(
                            width: (width - 16) / 9,
                            child: const Text('سعر الطرد',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 13))),
                        SizedBox(
                            width: (width - 16) / 9,
                            child: const Text('الكمية الحالية',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 13))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Products ListView
                  Expanded(
                    child: productsList.isEmpty
                        ? const Center(child: Text('لا يوجد منتجات مطابقة'))
                        : ListView.separated(
                            itemBuilder: (context, index) => ProductWidget(
                              productModel: productsList[index],
                            ),
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 4),
                            itemCount: productsList.length,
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

  Widget _buildInventoryKpiCard(
      String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withValues(alpha: 0.2),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style:
                          TextStyle(fontSize: 11, color: Colors.grey.shade700),
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: color),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
