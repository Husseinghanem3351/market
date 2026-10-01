import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/sales/data/models/sale_model.dart';
import 'package:market/features/sales/presentation/cubit/cubit.dart';
import 'package:market/features/sales/presentation/cubit/states.dart';
import 'package:market/features/sales/presentation/screens/sales.dart';
import 'package:market/global/global.dart';
import 'package:market/global/global_methods.dart';

class SaleWidget extends StatelessWidget {
  const SaleWidget({
    super.key,
    required this.productModel,
    required this.saleModel,
    required this.index,
  });

  final SaleModel saleModel;
  final int index;
  static double quantity = 0;
  final ProductModel productModel;

  void _showTierPricesMenu(BuildContext context, TapDownDetails details) {
    final position = details.globalPosition;
    final tiers = productModel.tierPrices ?? [];
    if (tiers.isEmpty) return;

    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        MediaQuery.of(context).size.width - position.dx,
        MediaQuery.of(context).size.height - position.dy,
      ),
      items: tiers.map((tier) {
        return PopupMenuItem(
          onTap: () {
            SalesCubit.get(context).applyTierPrice(index, tier.quantity, tier.price);
            SalesScreen.focusNode.requestFocus();
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${tier.quantity.toInt()} قطع',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 12),
              Text('${tier.price} ل.س',
                  style: const TextStyle(color: Colors.purple, fontWeight: FontWeight.bold)),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    quantity = productModel.quantity;
    double width = MediaQuery.sizeOf(context).width;
    TextEditingController quantityController = TextEditingController(
      text: saleModel.quantity.toString(),
    );
    TextEditingController priceController = TextEditingController(
      text: saleModel.price.toString(),
    );
    final bool hasTierPrices =
        productModel.tierPrices != null && productModel.tierPrices!.isNotEmpty;

    return BlocConsumer<SalesCubit, SalesStates>(
      builder: (BuildContext context, SalesStates state) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.grey.withValues(alpha: .1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                    onPressed: () {
                      SalesCubit.get(context).removeItem(
                        index,
                        parseDouble(priceController.text),
                      );
                      SalesScreen.focusNode.requestFocus();
                    },
                    icon: const Icon(Icons.delete, color: Colors.red)),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (hasTierPrices)
                      GestureDetector(
                        onTapDown: (details) => _showTierPricesMenu(context, details),
                        child: Container(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: Colors.purple.shade50,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.purple.shade200),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.layers, size: 14, color: Colors.purple),
                              SizedBox(width: 4),
                              Text('شرائح الكمية',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.purple,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    TextButton(
                      onPressed: () {
                        SalesCubit.get(context).sellPackageItem(index);
                        SalesScreen.focusNode.requestFocus();
                      },
                      child: const Text('طرد'),
                    ),
                    IconButton(
                      onPressed: () {
                        SalesCubit.get(context).changeQuantity(index, '+');
                        SalesScreen.focusNode.requestFocus();
                      },
                      icon: const Icon(Icons.add),
                      iconSize: 15,
                    ),
                    IconButton(
                      onPressed: () {
                        SalesCubit.get(context).changeQuantity(index, '-');
                        SalesScreen.focusNode.requestFocus();
                      },
                      icon: const Icon(Icons.remove),
                      iconSize: 15,
                    ),
                  ],
                ),
                SizedBox(
                  width: 100,
                  child: Text(
                    saleModel.productName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: SizedBox(
                    width: width / 9,
                    child: TextFormField(
                      controller: quantityController,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
                      ],
                      onFieldSubmitted: (value) {
                        double qty = parseDouble(value);
                        if (qty > 0) {
                          SalesCubit.get(context).updateItemQuantity(index, qty);
                        }
                        SalesScreen.focusNode.requestFocus();
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: SizedBox(
                    width: width / 9,
                    child: TextFormField(
                      controller: priceController,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))
                      ],
                      onFieldSubmitted: (value) {
                        double rawPrice = parseDouble(value);
                        if (rawPrice > 0) {
                          SalesCubit.get(context).updateItemPrice(index, rawPrice);
                        }
                        SalesScreen.focusNode.requestFocus();
                      },
                    ),
                  ),
                ),
                Text(
                  '$quantity',
                ),
                if (isUserAdmin)
                  IconButton(
                      onPressed: () {
                        editSaleDialog(context, productModel, index);
                      },
                      icon: const Icon(Icons.edit))
              ],
            ),
          ),
        );
      },
      listener: (context, state) {},
    );
  }
}
