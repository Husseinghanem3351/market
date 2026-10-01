import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/widgets/month_widget.dart';
import 'package:market/features/products/presentation/widgets/product_operation_widget.dart';

import '../../../../global/global.dart';
import '../cubit/states.dart';

class ProductOperations extends StatelessWidget {
  const ProductOperations({
    super.key,
 required this.productId,
  });


  final int productId;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<ProductsCubit, ProductsStates>(
        builder: (BuildContext context, ProductsStates state) {
          return Scaffold(
            appBar: AppBar(
              actions: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    children: [
                      const Text('المبيعات:'),
                      Text(sales.toString()),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Row(
                    children: [
                      const Text('المشتريات:'),
                      Text(purchases.toString()),
                    ],
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                TextButton(
                    onPressed: () {
                      ProductsCubit.get(context).changeShowOperations();
                    },
                    child: Text(
                      ProductsCubit.get(context).thisMonthOperations
                          ? 'عرض كل الأشهر'
                          : 'عرض هذا الشهر',
                    ),),
                if(ProductsCubit.get(context).thisMonthOperations)
                Expanded(
                  child: ListView.separated(
                    itemBuilder: (context, index) => ProductOperationWidget(
                      productOperationModel:ProductsCubit.get(context).productOperationsMonth[index],
                    ),
                    separatorBuilder: (context, index) => Container(
                      height: 5,
                      width: double.infinity,
                      color: Colors.black12,
                    ),
                    itemCount:ProductsCubit.get(context).productOperationsMonth.length,
                  ),
                ),
                if(!ProductsCubit.get(context).thisMonthOperations)
                  Expanded(
                    child: ListView.separated(
                      itemBuilder: (context, index) => MonthWidget(
                        date:ProductsCubit.get(context).months[index],
                         productId: productId,
                      ),
                      separatorBuilder: (context, index) => Container(
                        height: 5,
                        width: double.infinity,
                        color: Colors.black12,
                      ),
                      itemCount: ProductsCubit.get(context).months.length,
                    ),
                  ),
              ],
            ),
          );
        },
        listener: (BuildContext context, ProductsStates state) {},
      ),
    );
  }
}
