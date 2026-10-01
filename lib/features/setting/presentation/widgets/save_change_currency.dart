import 'package:flutter/material.dart';
import 'package:market/features/products/data/models/product_model.dart';
import 'package:market/features/setting/presentation/screens/edit_currency.dart';

import '../../../../global/global.dart';
import '../../../../global/widgets/default_button.dart';
import '../../../products/presentation/cubit/cubit.dart';

class SaveChangeCurrency extends StatelessWidget {
  const SaveChangeCurrency({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultButton(
      color: Colors.green,
      onPressed: () {
        EditCurrency.editingProducts.clear();
        final productsList = ProductsCubit.get(context).products ?? [];
        for (final element in productsList) {
          ProductModel productModel = ProductModel(
              id: element.id,
              name: element.name,
              quantity: element.quantity,
              buyingPrice: element.buyingPrice,
              sellingPrice: element.sellingPrice,
              dollarPrice: element.dollarPrice,
              packageQuantity: element.packageQuantity,
              packagePrice: element.packagePrice,
              buyingDollarPrice: element.buyingDollarPrice);
          double percentage =
              1 / double.parse(EditCurrency.priceController.text);
          double buyingPrice = percentage * element.buyingPrice;
          double sellingPrice = percentage * element.sellingPrice;
          minimumPrice = minimumPrice != 0 ? minimumPrice : 1;
          if (sellingPrice > (minimumPrice! * 50)) {
            double result = sellingPrice % (minimumPrice! * 2);
            if (result < minimumPrice!) {
              sellingPrice -= result;
            } else {
              sellingPrice += (minimumPrice! * 2) - result;
            }
          } else {
            if (sellingPrice % minimumPrice! < (minimumPrice! / 2.5)) {
              sellingPrice -= sellingPrice % minimumPrice!;
            } else {
              sellingPrice += minimumPrice! - (sellingPrice % minimumPrice!);
            }
          }
          productModel.buyingPrice = buyingPrice;
          productModel.sellingPrice = sellingPrice;
          EditCurrency.editingProducts.add(productModel);
        }
        ProductsCubit.get(context).changeDollarPrice();
      },
      textBtn: 'حفظ',
    );
  }
}
