import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/purchase/data/models/purchase_model.dart';
import 'package:market/features/purchase/presentation/cubit/cubit.dart';
import 'package:market/features/purchase/presentation/cubit/states.dart';
import 'package:market/features/purchase/presentation/widgets/purchase_widget.dart';
import 'package:market/global/global_methods.dart';
import 'package:market/global/widgets/default_button.dart';

import 'old_purchases.dart';

class PurchasesScreen extends StatelessWidget {
  const PurchasesScreen({
    super.key,
    required this.date,
    required this.isOld,
  });

  static List<PurchaseModel> purchases = [];
  final String date;
  final bool isOld;

  @override
  Widget build(BuildContext context) {
    purchases = PurchasesCubit.get(context).purchases;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<PurchasesCubit, PurchaseStates>(
        listener: (context, state) {},
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: Text('$date عمليات الشراء '),
            actions: [
              if (!isOld)
                DefaultButton(
                    onPressed: () {
                      PurchasesCubit.get(context).getPurchases();
                      navigateTo(context, const OldPurchases());
                    },
                    textBtn: 'عمليات شراء أقدم')
            ],
          ),
          body: ListView.separated(
            itemBuilder: (context, index) {
              double price =
                  (purchases[index].buyingPrice * purchases[index].quantity)
                      .roundToDouble();
              price -= price % 500;
              return PurchaseWidget(
                dateAndTime: purchases[index].dateAndTime.substring(0, 16),
                productName: purchases[index].productName,
                quantity: purchases[index].quantity,
                purchaseModel: purchases[index],
              );
            },
            separatorBuilder: (context, index) => Container(
              height: 1,
              width: double.infinity,
              color: Colors.black12,
            ),
            itemCount: purchases.length,
          ),
        ),
      ),
    );
  }
}
