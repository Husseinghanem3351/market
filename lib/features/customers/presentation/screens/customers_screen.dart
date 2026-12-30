import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/customers/data/models/customer_model.dart';
import 'package:market/global/widgets/default_text_form_field.dart';
import '../cubit/cubit.dart';
import '../cubit/states.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<CustomerCubit, CustomerStates>(
        builder: (context, state) {
          final allCustomers = CustomerCubit.get(context).customers;
          final filteredCustomers = searchQuery.trim().isEmpty
              ? allCustomers
              : allCustomers
                  .where((c) =>
                      c.name.toLowerCase().contains(searchQuery.toLowerCase()))
                  .toList();

          final int totalCustomers = allCustomers.length;
          final double totalDebt = allCustomers.fold(
              0.0, (sum, item) => sum + (item.deptAmount ?? 0));
          final int debtorCount =
              allCustomers.where((c) => (c.deptAmount ?? 0) > 0).length;

          return Scaffold(
            appBar: AppBar(
              title: const Text('إدارة حسابات الزبائن والديون',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            body: Column(
              children: [
                // 1. Header Analytics Cards
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      _buildSummaryCard(
                        'إجمالي الزبائن',
                        '$totalCustomers زبون',
                        Icons.people,
                        Colors.blue,
                      ),
                      const SizedBox(width: 12),
                      _buildSummaryCard(
                        'الزبائن المدينين',
                        '$debtorCount زبون مدين',
                        Icons.person_search,
                        Colors.orange.shade800,
                      ),
                      const SizedBox(width: 12),
                      _buildSummaryCard(
                        'إجمالي الديون المستحقة',
                        '$totalDebt ل.س',
                        Icons.account_balance,
                        Colors.red.shade700,
                      ),
                    ],
                  ),
                ),

                // 2. Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: DefaultFormField(
                    controller: searchController,
                    hintText: 'بحث باسم الزبون...',
                    onChanged: (val) {
                      setState(() {
                        searchQuery = val;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 12),

                // 3. Customers List
                Expanded(
                  child: filteredCustomers.isEmpty
                      ? const Center(child: Text('لا يوجد زبائن مطايقين للبحث'))
                      : ListView.builder(
                          itemCount: filteredCustomers.length,
                          itemBuilder: (context, index) => CustomerWidget(
                            customerModel: filteredCustomers[index],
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

  Widget _buildSummaryCard(
      String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.2),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style:
                        TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold, color: color),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CustomerWidget extends StatelessWidget {
  const CustomerWidget({super.key, required this.customerModel});

  final CustomerModel customerModel;

  @override
  Widget build(BuildContext context) {
    final double dept = customerModel.deptAmount ?? 0;
    final bool hasDept = dept > 0;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          await CustomerCubit.get(context)
              .navigateToAccountStatement(customerModel, context);
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Avatar Circle
              CircleAvatar(
                radius: 24,
                backgroundColor:
                    hasDept ? Colors.red.shade100 : Colors.green.shade100,
                child: Icon(
                  Icons.person,
                  color: hasDept ? Colors.red.shade700 : Colors.green.shade700,
                  size: 26,
                ),
              ),
              const SizedBox(width: 16),

              // Customer Name & Debt Status Badge
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customerModel.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color:
                            hasDept ? Colors.red.shade50 : Colors.green.shade50,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: hasDept
                              ? Colors.red.shade200
                              : Colors.green.shade200,
                        ),
                      ),
                      child: Text(
                        hasDept ? 'مدين: $dept ل.س' : 'خالي الديون',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: hasDept
                              ? Colors.red.shade700
                              : Colors.green.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Tap hint & Actions
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      await CustomerCubit.get(context)
                          .navigateToAccountStatement(customerModel, context);
                    },
                    icon: const Icon(Icons.receipt_long, size: 16),
                    label: const Text('كشف الحساب',
                        style: TextStyle(fontSize: 12)),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'كشف الحساب المؤرشف',
                    onPressed: () async {
                      await CustomerCubit.get(context)
                          .navigateToArchivedAccountStatement(
                              customerModel, context);
                    },
                    icon: const Icon(Icons.archive_outlined),
                  ),
                  IconButton(
                    tooltip: 'حذف الزبون',
                    onPressed: () {
                      CustomerCubit.get(context).deleteCustomer(
                        customerModel,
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
