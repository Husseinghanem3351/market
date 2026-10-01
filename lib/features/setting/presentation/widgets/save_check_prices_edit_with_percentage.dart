import 'package:flutter/material.dart';
import 'package:market/features/products/data/models/product_model.dart';

import '../../../../global/global.dart';
import '../../../../global/widgets/default_button.dart';
import '../../../products/presentation/cubit/cubit.dart';
import '../screens/edit_price_with_percentage.dart';

class SaveCheckPricesEditWithPercentage extends StatelessWidget {
  const SaveCheckPricesEditWithPercentage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultButton(
      color: Colors.green,
      onPressed: () {
        EditPriceWithPercentage.editingProducts.clear();
        ProductsCubit.get(context).products?.forEach(
          (element) {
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
            double percentage = double.parse(
                    EditPriceWithPercentage.percentageController.text) /
                100;
            double buyingPrice = percentage * element.buyingPrice;
            double sellingPrice = percentage * element.sellingPrice;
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
            EditPriceWithPercentage.editingProducts.add(productModel);
          },
        );
        ProductsCubit.get(context).changeDollarPrice();
      },
      textBtn: 'حفظ',
    );
  }
}
