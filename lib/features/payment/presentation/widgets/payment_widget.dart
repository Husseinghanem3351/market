import 'package:flutter/material.dart';
import 'package:market/features/payment/data/models/payment_model.dart';
import 'package:market/features/payment/presentation/cubit/cubit.dart';

class PaymentWidget extends StatelessWidget {
  const PaymentWidget({super.key, required this.paymentModel});

  final PaymentModel paymentModel;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            // Expense Icon Avatar
            CircleAvatar(
              radius: 24,
              backgroundColor: Colors.red.shade50,
              child: Icon(Icons.payments_outlined,
                  color: Colors.red.shade700, size: 26),
            ),
            const SizedBox(width: 16),

            // Expense Description & Date
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    paymentModel.description,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.calendar_today,
                          size: 13, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text(
                        paymentModel.dateAndTime.length >= 16
                            ? paymentModel.dateAndTime.substring(0, 16)
                            : paymentModel.dateAndTime,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Icon(Icons.person_outline,
                          size: 13, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text(
                        paymentModel.userName,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Amount Badge & Delete Button
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(
                    '${paymentModel.amount} ل.س',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'حذف المصروف',
                  onPressed: () {
                    PaymentCubit.get(context).deletePayment(
                      paymentModel.id!,
                      paymentModel.amount,
                    );
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
