import 'package:flutter/material.dart';
import 'package:market/features/purchase/data/models/purchase_model.dart';
import 'package:market/features/purchase/presentation/cubit/cubit.dart';
import 'package:market/global/widgets/default_button.dart';

class PurchaseWidget extends StatelessWidget {
  const PurchaseWidget({
    super.key,
    required this.dateAndTime,
    required this.productName,
    required this.quantity,
    required this.purchaseModel,
  });

  final String dateAndTime;
  final String productName;
  final double quantity;
  final PurchaseModel purchaseModel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
            color: Colors.blueGrey.withOpacity(.3),
            borderRadius: BorderRadius.circular(10)),
        child: Row(
          children: [
            Column(

              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(dateAndTime),
                Row(
                  children: [
                    const Text('الاسم'),
                    const SizedBox(
                      width: 50,
                    ),
                    Text(productName),
                  ],
                ),
                Row(
                  children: [
                    const Text('الكمية'),
                    const SizedBox(
                      width: 50,
                    ),
                    Text('$quantity'),
                  ],
                ),
                Row(
                  children: [
                    const Text('السعر'),
                    const SizedBox(
                      width: 50,
                    ),
                    Text('${purchaseModel.buyingPrice}'),
                  ],
                ),

              ],
            ),
            const Spacer(),
            DefaultButton(onPressed: ()  {
              PurchasesCubit.get(context).deletePurchase(purchaseModel,context);
            },
              btn: const Icon(Icons.delete),
            )
          ],
        ),
      ),
    );
  }
}
