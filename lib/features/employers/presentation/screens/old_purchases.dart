import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/purchase/presentation/cubit/cubit.dart';
import 'package:market/features/purchase/presentation/cubit/states.dart';

import '../../../purchase/presentation/widgets/day_purchases_widget.dart';

class OldPurchases extends StatelessWidget {
  const OldPurchases({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<PurchasesCubit, PurchaseStates>(
        listener: (context, state) {},
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            leading: IconButton(
                onPressed: () async {
                  PurchasesCubit.get(context).popPurchase(
                    context,
                  );
                },
                icon: const Icon(Icons.arrow_back)),
            title: const Text('عمليات الشراء الأقدم'),
          ),
          body: ListView.separated(
            separatorBuilder: (context, index) => Divider(
              height: 20,
              color: Colors.green.withOpacity(.2),
            ),
            itemCount: PurchasesCubit.get(context).dates.length,
            itemBuilder: (context, index) => DayPurchasesWidget(
              date: PurchasesCubit.get(context).dates[index],
            ),
          ),
        ),
      ),
    );
  }
}
