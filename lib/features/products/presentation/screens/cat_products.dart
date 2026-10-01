import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/cubit/states.dart';
import 'package:market/features/products/presentation/widgets/product_widget.dart';
import 'package:market/global/widgets/default_button.dart';

class CatProducts extends StatelessWidget {
  const CatProducts(
      {super.key,
      required this.products,
      required this.catId,
      required this.catName,});

  final List<ProductModel> products;
  final int catId;
  final String catName;

  @override
  Widget build(BuildContext context) {
    double width=MediaQuery.of(context).size.width;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<ProductsCubit, ProductsStates>(
        builder: (BuildContext context, ProductsStates state) => Scaffold(
          appBar: AppBar(
            title: Text(catName),
            actions: [
              DefaultButton(
                onPressed: () {
                  ProductsCubit.get(context)
                      .navigateToChooseProducts(context, catId);
                },
                textBtn: 'اضافة منتجات جديدة',
              ),
              DefaultButton(
                onPressed: () {
                  ProductsCubit.get(context).navigateToCatOperations(context);
                },
                textBtn: 'حركة المبيع والشراء للصنف',
              )
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    SizedBox(
                        width: (width - 16) / 9, child: const Text('المنتج')),
                    SizedBox(
                        width: (width - 16) / 9,
                        child: const Text('سعر البيع')),
                    SizedBox(
                        width: (width - 16) / 9,
                        child: const Text('سعر الشراء')),
                    SizedBox(
                        width: (width - 16) / 9,
                        child: const Text('سعر البيع بالدولار')),
                    SizedBox(
                        width: (width - 16) / 9,
                        child: const Text('سعر الشراء بالدولار')),
                    SizedBox(
                        width: (width - 16) / 9,
                        child: const Text('كمية الطرد')),
                    SizedBox(
                        width: (width - 16) / 9,
                        child: const Text('سعر الطرد')),
                    SizedBox(
                        width: (width - 16) / 9, child: const Text('الكمية')),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  itemBuilder: (context, index) => ProductWidget(
                    productModel: products[index],
                  ),
                  separatorBuilder: (context, index) => Divider(
                    color: Colors.grey.withOpacity(.1),
                  ),
                  itemCount: products.length,
                ),
              ),
            ],
          ),
        ),
        listener: (context, state) {},
      ),
    );
  }
}
