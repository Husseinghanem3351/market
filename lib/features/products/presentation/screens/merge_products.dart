import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/cubit/states.dart';
import 'package:market/features/products/presentation/screens/merge_products_info.dart';
import 'package:market/features/products/presentation/widgets/product_widget.dart';
import 'package:market/global/global_methods.dart';
import 'package:market/global/widgets/default_button.dart';
import '../../../../global/widgets/default_text_form_field.dart';

class UpdateNewProducts extends StatelessWidget {
  const UpdateNewProducts({super.key});

  static TextEditingController searchController = TextEditingController();
  static final ScrollController _myController1 = ScrollController();
  static final ScrollController _myController2 = ScrollController();

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.sizeOf(context).width;

    return BlocConsumer<ProductsCubit, ProductsStates>(
      listener: (context, state) {},
      builder: (context, state) {
        final selectedCatProducts =
            ProductsCubit.get(context).categoryProducts ?? [];
        final allProducts = ProductsCubit.get(context).products ?? [];

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('أداة دمج المنتجات وتوحيد الكميات والباركودات',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              leading: IconButton(
                onPressed: () {
                  ProductsCubit.get(context).getProducts();
                  searchController.clear();
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.arrow_back),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: SizedBox(
                    width: width / 3,
                    child: DefaultFormField(
                      controller: searchController,
                      hintText: 'بحث عن منتج...',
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
                  // Info Header Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.deepOrange.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.deepOrange.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.merge_type, color: Colors.deepOrange),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'حدد الأصناف المتكررة التي ترغب بدمجها، وسيتم جمع كمياتها وتجميع باركوداتها في صنف موحد واحد.',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.deepOrange.shade900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Dual Panels
                  Expanded(
                    child: Row(
                      children: [
                        // Left Panel: Selected Products
                        Expanded(
                          child: Column(
                            children: [
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.deepOrange.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'الأصناف المحددة للدمج (${selectedCatProducts.length} صنف)',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.deepOrange.shade900,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Expanded(
                                child: ListView.separated(
                                  controller: _myController1,
                                  itemBuilder: (context, index) {
                                    return Row(
                                      children: [
                                        Expanded(
                                          child: ProductWidget(
                                            isCat: true,
                                            productModel:
                                                selectedCatProducts[index],
                                          ),
                                        ),
                                        Checkbox(
                                          activeColor: Colors.deepOrange,
                                          onChanged: (value) {
                                            ProductsCubit.get(context)
                                                .addOrRemoveProduct(false, index);
                                          },
                                          value: true,
                                        ),
                                      ],
                                    );
                                  },
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(height: 4),
                                  itemCount: selectedCatProducts.length,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Right Panel: Available Products
                        Expanded(
                          child: Column(
                            children: [
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'كافة منتجات المتجر المتاحة الاختيار',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Expanded(
                                child: ListView.separated(
                                  controller: _myController2,
                                  itemBuilder: (context, index) {
                                    return Row(
                                      children: [
                                        Expanded(
                                          child: ProductWidget(
                                            isCat: true,
                                            productModel: allProducts[index],
                                          ),
                                        ),
                                        Checkbox(
                                          onChanged: (value) {
                                            ProductsCubit.get(context)
                                                .addOrRemoveProduct(true, index);
                                          },
                                          value: false,
                                        ),
                                      ],
                                    );
                                  },
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(height: 4),
                                  itemCount: allProducts.length,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Action Button
                        Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: Center(
                            child: DefaultButton(
                              color: Colors.deepOrange.shade700,
                              onPressed: () {
                                if (selectedCatProducts.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'يرجى تحديد منتج واحد على الأقل للدمج')),
                                  );
                                  return;
                                }
                                navigateTo(context, const UpdateProduct());
                              },
                              textBtn: 'متابعة وتحديد بيانات المنتج المدمج',
                            ),
                          ),
                        ),
                      ],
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
