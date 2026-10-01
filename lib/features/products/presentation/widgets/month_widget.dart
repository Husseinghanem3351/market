import 'package:flutter/material.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';

class MonthWidget extends StatelessWidget {
  const MonthWidget({
    super.key,
    required this.date,
    this.productId,
  });

  final String date;
  final int? productId;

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
                  fontWeight: FontWeight.bold,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                child: TextButton(
                  child: const Text('عرض الكل'),
                  onPressed: () async {
                    if (productId != null) {
                      ProductsCubit.get(context).navigateToProductOperation(
                        productId!,
                        context,
                        date: date,
                      );
                    } else {
                      ProductsCubit.get(context).navigateToCatOperations(
                        context,
                        date: date,
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
