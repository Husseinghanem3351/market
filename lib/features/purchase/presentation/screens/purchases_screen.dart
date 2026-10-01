import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/purchase/data/models/purchase_model.dart';
import 'package:market/features/purchase/presentation/cubit/cubit.dart';
import 'package:market/features/purchase/presentation/cubit/states.dart';
import 'package:market/features/purchase/presentation/screens/companies_screen.dart';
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
    final double totalPurchasesAmount = purchases.fold(
      0.0,
      (sum, item) => sum + (item.buyingPrice * item.quantity),
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<PurchasesCubit, PurchaseStates>(
        listener: (context, state) {},
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: Text('سجل مشتريات $date',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: DefaultButton(
                    onPressed: () {
                      PurchasesCubit.get(context).getPurchases();
                      PurchasesCubit.get(context).getCompanies();
                      navigateTo(context, const CompaniesScreen());
                    },
                    textBtn: 'إدارة الشركات والديون'),
              ),
              if (!isOld)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: DefaultButton(
                      color: Colors.blueGrey,
                      onPressed: () {
                        PurchasesCubit.get(context).getPurchases();
                        navigateTo(context, const OldPurchases());
                      },
                      textBtn: 'سجل مشتريات أقدم'),
                ),
            ],
          ),
          body: Column(
            children: [
              // Summary KPI Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.teal.shade200),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.teal.shade100,
                            child: const Icon(Icons.shopping_bag,
                                color: Colors.teal),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('إجمالي تكلفة المشتريات',
                                  style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade700)),
                              const SizedBox(height: 2),
                              Text(
                                '$totalPurchasesAmount ل.س',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.teal.shade900,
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
                          border: Border.all(color: Colors.teal.shade200),
                        ),
                        child: Text(
                          'عدد العمليات: ${purchases.length}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.teal.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Purchases ListView
              Expanded(
                child: purchases.isEmpty
                    ? const Center(child: Text('لا يوجد عمليات شراء مسجلة'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: purchases.length,
                        itemBuilder: (context, index) {
                          return PurchaseWidget(
                            dateAndTime: purchases[index].dateAndTime.length >= 16
                                ? purchases[index].dateAndTime.substring(0, 16)
                                : purchases[index].dateAndTime,
                            productName: purchases[index].productName,
                            quantity: purchases[index].quantity,
                            purchaseModel: purchases[index],
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
