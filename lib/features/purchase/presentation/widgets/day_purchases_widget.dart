import 'package:flutter/material.dart';
import 'package:market/features/purchase/presentation/cubit/cubit.dart';

class DayPurchasesWidget extends StatelessWidget {
  const DayPurchasesWidget({
    super.key,
    required this.date,
  });

  final String date;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.blueGrey.withOpacity(.2),
      height: 80,
      child: Column(
        children: [
          Row(
            children: [
              Text(
                date,
                style: const TextStyle(
                    fontSize: 20,
                    color: Colors.black,
                    fontWeight: FontWeight.bold),
              ),
              TextButton(
                child: const Text('عرض الكل'),
                onPressed: ()  {
                  PurchasesCubit.get(context).navigateToOldPurchases(context: context, date: date);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
