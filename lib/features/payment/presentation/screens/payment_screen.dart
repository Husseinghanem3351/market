import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/payment/data/models/payment_model.dart';
import 'package:market/features/payment/presentation/cubit/cubit.dart';
import 'package:market/features/payment/presentation/cubit/states.dart';
import 'package:market/features/payment/presentation/widgets/payment_widget.dart';
import 'package:market/global/global_methods.dart';
import 'package:market/global/widgets/default_button.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  static List<PaymentModel> payments = [];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<PaymentCubit, PaymentStates>(
        listener: (context, state) {},
        builder: (context, state) {
          payments = PaymentCubit.get(context).payments ?? [];
          final double totalAmount =
              payments.fold(0.0, (sum, item) => sum + item.amount);

          return Scaffold(
            appBar: AppBar(
              title: const Text('سجل مصاريف ومدفوعات المتجر',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              actions: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: DefaultButton(
                    color: Colors.red.shade700,
                    onPressed: () {
                      addPayment(context);
                    },
                    textBtn: 'إضافة مصروف جديد',
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                // Summary Header KPI Card
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.red.shade100,
                              child: Icon(Icons.payments,
                                  color: Colors.red.shade700),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('إجمالي النفقات والمصاريف',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade700)),
                                const SizedBox(height: 2),
                                Text(
                                  '$totalAmount ل.س',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red.shade800,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Text(
                            'عدد العمليات: ${payments.length}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.red.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Payment List
                Expanded(
                  child: payments.isEmpty
                      ? const Center(child: Text('لا يوجد مصاريف مسجلة'))
                      : ListView.builder(
                          itemCount: payments.length,
                          itemBuilder: (context, index) {
                            return PaymentWidget(
                              paymentModel: payments[index],
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
