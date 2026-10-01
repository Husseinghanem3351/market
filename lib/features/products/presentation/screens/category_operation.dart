import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/products/data/models/product_operation_model.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/cubit/states.dart';
import 'package:market/features/products/presentation/widgets/product_operation_widget.dart';

import '../../../../global/global.dart';
import '../widgets/month_widget.dart';

class CategoryOperation extends StatelessWidget {
  const CategoryOperation({
    super.key,
    required this.operations,
  });

  final List<ProductOperationModel> operations;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductsCubit, ProductsStates>(
      builder: (BuildContext context, ProductsStates state) {
        return Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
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
                    ),
                  ),
                  if (ProductsCubit.get(context).thisMonthOperations)
                    Expanded(
                      child: ListView.separated(
                        itemBuilder: (context, index) => ProductOperationWidget(
                          productOperationModel: ProductsCubit.get(context)
                              .categoryOperationsMonth[index],
                        ),
                        separatorBuilder: (context, index) => Container(
                          height: 5,
                          width: double.infinity,
                          color: Colors.black12,
                        ),
                        itemCount: ProductsCubit.get(context)
                            .categoryOperationsMonth
                            .length,
                      ),
                    ),
                  if (!ProductsCubit.get(context).thisMonthOperations)
                    Expanded(
                      child: ListView.separated(
                        itemBuilder: (context, index) => MonthWidget(
                          date: ProductsCubit.get(context).months[index],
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
            ));
      },
      listener: (BuildContext context, ProductsStates state) {},
    );
  }
}
