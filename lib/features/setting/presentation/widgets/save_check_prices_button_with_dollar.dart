import 'package:flutter/material.dart';
import 'package:market/global/global.dart';

import '../../../../global/widgets/default_button.dart';
import '../../../products/presentation/cubit/cubit.dart';
import '../screens/edit_dollar_price.dart';

class SaveCheckPricesButtonWithDollar extends StatelessWidget {
  const SaveCheckPricesButtonWithDollar({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultButton(
      color: Colors.green,
      onPressed: () {
        EditDollarPrice.newDollarPrice = double.parse(EditDollarPrice.dollarController.text);
        EditDollarPrice.editingProducts.clear();
        ProductsCubit.get(context).products?.forEach(
              (element) {
            // &&
            //                         element.buyingDollarPrice != null &&
            //                         element.buyingDollarPrice != 0)
            if (element.dollarPrice != null &&
                element.dollarPrice != 0 ) {
              double newPrice = (EditDollarPrice.newDollarPrice * element.dollarPrice!)
                  .roundToDouble();
              double newBuyPrice =
              (EditDollarPrice.newDollarPrice * (element.buyingDollarPrice??0))
                  .roundToDouble();
              if(newPrice>(minimumPrice!*50)){
                double result=newPrice%(minimumPrice!*2);
                if(result<minimumPrice!){
                  newPrice-=result;
                }
                else{
                  newPrice+=(minimumPrice!*2)-result;
                }
              }
              else {
                if(newPrice % minimumPrice!<(minimumPrice!/2.5)) {
                  newPrice -= newPrice % minimumPrice!;
                }
                else{
                  newPrice+=minimumPrice! -(newPrice%minimumPrice!);
                }
              }
              element.buyingPrice=newBuyPrice==0?element.buyingPrice:newBuyPrice;
              element.sellingPrice = newPrice;
              EditDollarPrice.editingProducts.add(element);
            }
          },
        );
        ProductsCubit.get(context).changeDollarPrice();
      },
      textBtn: 'حفظ',
    );
  }
}
