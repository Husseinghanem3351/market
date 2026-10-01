import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/purchase/data/models/company_model.dart';
import 'package:market/features/purchase/data/models/purchase_model.dart';
import 'package:market/features/purchase/presentation/cubit/cubit.dart';
import 'package:market/features/purchase/presentation/cubit/states.dart';
import '../../../../global/global_methods.dart';
import '../../../../global/widgets/default_button.dart';

class CompanyAccount extends StatelessWidget {
  const CompanyAccount({
    required this.companyInvoices,
    super.key,
  });

  final List<PurchasesInvoice> companyInvoices;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<PurchasesCubit, PurchaseStates>(
        listener: (context, state) {},
        builder: (context, state) {
          final company = PurchasesCubit.get(context).currentCompany!;
          final double dept = company.deptAmount ?? 0;

          return Scaffold(
            appBar: AppBar(
              leading: IconButton(
                onPressed: () {
                  PurchasesCubit.get(context).currentCompany = null;
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.arrow_back),
              ),
              title: Text(company.name,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              actions: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: DefaultButton(
                    color: Colors.green,
                    onPressed: () {
                      addAmountToCompany(
                        context,
                        company,
                      );
                    },
                    textBtn: 'إضافة دفعة للشركة',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: DefaultButton(
                    color: Colors.red,
                    onPressed: () {
                      PurchasesCubit.get(context).deleteCompanyInvoices(
                        context,
                        company.id!,
                      );
                    },
                    textBtn: 'حذف الفواتير',
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                // Supplier Debt Summary Card Header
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
                              child: const Icon(Icons.business, color: Colors.teal),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('الديون المستحقة للمورد',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade700)),
                                const SizedBox(height: 2),
                                Text(
                                  '$dept ل.س',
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
                            'عدد الفواتير: ${companyInvoices.length}',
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

                // Invoices List
                Expanded(
                  child: companyInvoices.isEmpty
                      ? const Center(child: Text('لا يوجد فواتير مسجلة لهذه الشركة'))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: companyInvoices.length,
                          itemBuilder: (context, index) => CompanyInvoice(
                            purchasesInvoice: companyInvoices[index],
                            companyModel: company,
                          ),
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

class CompanyInvoice extends StatelessWidget {
  const CompanyInvoice(
      {super.key, required this.purchasesInvoice, required this.companyModel});

  final PurchasesInvoice purchasesInvoice;
  final CompanyModel companyModel;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date & Invoice ID
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.receipt, size: 18, color: Colors.teal),
                    const SizedBox(width: 6),
                    Text(
                      'فاتورة شراء رقم #${purchasesInvoice.id ?? ""}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Text(
                  purchasesInvoice.dateAndTime.length >= 16
                      ? purchasesInvoice.dateAndTime.substring(0, 16)
                      : purchasesInvoice.dateAndTime,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),

            // Items Table Header
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 4.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(flex: 3, child: Text('اسم المنتج', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                  Expanded(flex: 1, child: Text('الكمية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                  Expanded(flex: 2, child: Text('سعر الشراء', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                ],
              ),
            ),
            const Divider(),

            // Items List
            ...List<Widget>.generate(
              purchasesInvoice.purchases.length,
              (index) {
                final item = purchasesInvoice.purchases[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(flex: 3, child: Text(item.productName)),
                      Expanded(flex: 1, child: Text('${item.quantity}')),
                      Expanded(flex: 2, child: Text('${item.buyingPrice} ل.س')),
                    ],
                  ),
                );
              },
            ),

            const Divider(),
            const SizedBox(height: 6),

            // Financial Footer: Total, Paid, Note
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('الإجمالي: ${purchasesInvoice.price} ل.س',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
                Text('الدفعة: ${purchasesInvoice.payingAmount} ل.س',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade800)),
              ],
            ),
            if (purchasesInvoice.note.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('ملاحظة: ${purchasesInvoice.note}',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
            ],
          ],
        ),
      ),
    );
  }
}
