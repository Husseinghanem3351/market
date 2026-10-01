import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/cubit/states.dart';
import 'package:market/features/products/presentation/widgets/product_widget.dart';
import 'package:market/global/widgets/default_button.dart';
import '../../../../global/widgets/default_text_form_field.dart';

class ChooseCategoryProducts extends StatelessWidget {
  const ChooseCategoryProducts({super.key, required this.catId});

  final int catId;
  static TextEditingController searchController = TextEditingController();
  static final ScrollController _myController1 = ScrollController();
  static final ScrollController _myController2 = ScrollController();

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.sizeOf(context).width;

    return BlocConsumer<ProductsCubit, ProductsStates>(
      listener: (context, state) {},
      builder: (context, state) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('تخصيص وإضافة المنتجات للصنف',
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
                          .searchProductByNameInCat(searchController.text, catId);
                    },
                  ),
                ),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                // 1. Current Category Products Column
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.deepPurple.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.deepPurple.shade200),
                        ),
                        child: const Text('منتجات هذا الصنف حالياً',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.deepPurple)),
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
                                    productModel: ProductsCubit.get(context)
                                        .categoryProducts![index],
                                  ),
                                ),
                                Checkbox(
                                  activeColor: Colors.deepPurple,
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
                              const SizedBox(height: 6),
                          itemCount: ProductsCubit.get(context)
                                  .categoryProducts
                                  ?.length ??
                              0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),

                // 2. All Available Products Column
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: const Text('جميع منتجات المتجر المتاحة',
                            style: TextStyle(fontWeight: FontWeight.bold)),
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
                                    productModel: ProductsCubit.get(context)
                                        .products![index],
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
                              const SizedBox(height: 6),
                          itemCount: ProductsCubit.get(context)
                                  .products
                                  ?.length ??
                              0,
                        ),
                      ),
                    ],
                  ),
                ),

                // Save Changes Button
                Padding(
                  padding: const EdgeInsets.only(right: 12.0),
                  child: Center(
                    child: DefaultButton(
                      color: Colors.deepPurple,
                      onPressed: () {
                        ProductsCubit.get(context).addProductsToCat(catId);
                        Navigator.pop(context);
                      },
                      textBtn: 'حفظ التغييرات',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
