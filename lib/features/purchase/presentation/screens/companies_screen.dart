import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/purchase/data/models/company_model.dart';
import '../cubit/cubit.dart';
import '../cubit/states.dart';

class CompaniesScreen extends StatelessWidget {
  const CompaniesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<PurchasesCubit, PurchaseStates>(
        builder: (context, state) {
          final companies = PurchasesCubit.get(context).companies;
          final double totalCompanyDept = companies.fold(
              0.0, (sum, item) => sum + (item.deptAmount ?? 0));

          return Scaffold(
            appBar: AppBar(
              title: const Text('إدارة الشركات والموردين',
                  style: TextStyle(fontWeight: FontWeight.bold)),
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
                              child: const Icon(Icons.business, color: Colors.teal),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('إجمالي ديون الشركات والموردين',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade700)),
                                const SizedBox(height: 2),
                                Text(
                                  '$totalCompanyDept ل.س',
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
                            'عدد الموردين: ${companies.length}',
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

                // Companies List
                Expanded(
                  child: companies.isEmpty
                      ? const Center(child: Text('لا يوجد شركات مسجلة'))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: companies.length,
                          itemBuilder: (context, index) => CompanyWidget(
                            companyModel: companies[index],
                          ),
                        ),
                ),
              ],
            ),
          );
        },
        listener: (context, state) {},
      ),
    );
  }
}

class CompanyWidget extends StatelessWidget {
  const CompanyWidget({super.key, required this.companyModel});

  final CompanyModel companyModel;

  @override
  Widget build(BuildContext context) {
    final double dept = companyModel.deptAmount ?? 0;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          await PurchasesCubit.get(context)
              .navigateToCompanyAccount(companyModel, context);
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.teal.shade100,
                child: const Icon(Icons.business, color: Colors.teal, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      companyModel.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'الديون المستحقة: $dept ل.س',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal.shade800,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      await PurchasesCubit.get(context)
                          .navigateToCompanyAccount(companyModel, context);
                    },
                    icon: const Icon(Icons.receipt_long, size: 16),
                    label: const Text('كشف الفواتير',
                        style: TextStyle(fontSize: 12)),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'حذف الشركة',
                    onPressed: () {
                      PurchasesCubit.get(context).deleteCompany(
                        companyModel,
                        context,
                      );
                    },
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
