import 'package:flutter/material.dart';
import 'package:market/features/sales/presentation/screens/sales.dart';

class RowDescribeInvoiceWidget extends StatelessWidget {
  const RowDescribeInvoiceWidget({super.key});

  @override
  Widget build(BuildContext context) {
    double width = SalesScreen.size.width;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFCCFBF1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF99F6E4)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(width: width / 10),
          SizedBox(width: width / 10),
          SizedBox(
            width: width / 10,
            child: const Text(
              'المنتج',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF0F766E),
              ),
            ),
          ),
          SizedBox(
            width: width / 10,
            child: const Text(
              'الكمية',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF0F766E),
              ),
            ),
          ),
          SizedBox(
            width: width / 10,
            child: const Text(
              'السعر الكلي',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF0F766E),
              ),
            ),
          ),
          SizedBox(
            width: width / 10,
            child: const Text(
              'الكمية بالمخزون',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF0F766E),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
