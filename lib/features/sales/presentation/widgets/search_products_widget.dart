import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/sales/presentation/cubit/states.dart';
import 'package:market/features/sales/presentation/screens/sales.dart';

import '../cubit/cubit.dart';

class SearchProductsWidget extends StatelessWidget {
  const SearchProductsWidget({
    super.key,
    required this.isAdminCustomer,
  });

  final bool? isAdminCustomer;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SalesCubit, SalesStates>(
      builder: (BuildContext context, SalesStates state) {
        final productsList = SalesCubit.get(context).productsByName ?? [];

        if (productsList.isEmpty) {
          return const Expanded(
            child: Center(
              child: Text(
                'لا توجد نتائج بحث مجمعة',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ),
          );
        }

        return Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 140,
              childAspectRatio: 1.1,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: productsList.length,
            itemBuilder: (context, index) {
              final product = productsList[index];
              final bool inStock = product.quantity > 0;
              final bool hasTiers =
                  product.tierPrices != null && product.tierPrices!.isNotEmpty;

              return InkWell(
                onSecondaryTapDown: (details) {
                  final position = details.globalPosition;
                  showMenu(
                    position: RelativeRect.fromLTRB(
                      position.dx,
                      position.dy,
                      MediaQuery.of(context).size.width - position.dx,
                      MediaQuery.of(context).size.height - position.dy,
                    ),
                    context: context,
                    items: [
                      PopupMenuItem(
                        child: TextButton(
                          onPressed: () {
                            SalesCubit.get(context).addProductToCache(product.id!);
                            Navigator.pop(context);
                          },
                          child: const Text('إضافة إلى المفضلة/الكاش'),
                        ),
                      ),
                      if (SalesScreen.searchByNAmeController.text.isEmpty)
                        PopupMenuItem(
                          child: TextButton(
                            onPressed: () {
                              SalesCubit.get(context).removeProductOfCache(product.id!);
                              Navigator.pop(context);
                            },
                            child: const Text('حذف من المفضلة/الكاش'),
                          ),
                        ),
                    ],
                  );
                },
                onTap: () {
                  SalesCubit.get(context)
                      .searchProductId(product.id!, isAdminCustomer);
                  SalesScreen.focusNode.requestFocus();
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: inStock ? Colors.blue.shade100 : Colors.red.shade100,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(
                              color: inStock
                                  ? Colors.green.shade50
                                  : Colors.red.shade50,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${product.quantity.toInt()} متوفر',
                              style: TextStyle(
                                fontSize: 10,
                                color: inStock
                                    ? Colors.green.shade700
                                    : Colors.red.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (hasTiers)
                            const Icon(Icons.layers,
                                size: 14, color: Colors.purple)
                        ],
                      ),
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${product.sellingPrice} ل.س',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.blue.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
      listener: (context, state) {},
    );
  }
}
