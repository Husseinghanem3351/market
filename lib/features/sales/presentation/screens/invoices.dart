import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/sales/presentation/cubit/cubit.dart';
import 'package:market/features/sales/presentation/cubit/states.dart';
import 'package:market/features/sales/presentation/screens/day_invoices.dart';
import 'package:market/features/sales/presentation/screens/return_invoices_screen.dart';
import 'package:market/features/sales/presentation/widgets/day_invoices_widget.dart';
import 'package:market/global/global_methods.dart';

class Invoices extends StatelessWidget {
  const Invoices({super.key});

  static double total = 0;
  static double reward = 0;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SalesCubit, SalesStates>(
      listener: (context, state) {},
      builder: (context, state) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () {
                total = 0;
                reward = 0;
                Navigator.pop(context);
              },
              icon: const Icon(Icons.arrow_back),
            ),
            title: const Text('سجل المبيعات والفواتير',
                style: TextStyle(fontWeight: FontWeight.bold)),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: OutlinedButton.icon(
                  onPressed: () {
                    navigateTo(
                      context,
                      ReturnInvoicesScreen(
                        invoices: SalesCubit.get(context).returnInvoices,
                      ),
                    );
                  },
                  icon: const Icon(Icons.assignment_return, size: 18),
                  label: const Text('الفواتير المرتجعة'),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              // Summary KPI Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    _buildKpiCard(
                      'إجمالي مبيعات اليوم',
                      '$total ل.س',
                      Icons.point_of_sale,
                      Colors.blue,
                    ),
                    const SizedBox(width: 12),
                    _buildKpiCard(
                      'إجمالي الأرباح',
                      '${reward.roundToDouble()} ل.س',
                      Icons.trending_up,
                      Colors.green,
                    ),
                    const SizedBox(width: 12),
                    _buildKpiCard(
                      'عدد فواتير اليوم',
                      '${SalesCubit.get(context).todayInvoices.length} فاتورة',
                      Icons.receipt,
                      Colors.purple,
                    ),
                  ],
                ),
              ),

              // View Toggle Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      !SalesCubit.get(context).showWayInvoices
                          ? 'استعراض فواتير اليوم'
                          : 'استعراض كافة التواريخ واليوميات',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                            value: false, label: Text('مبيعات اليوم')),
                        ButtonSegment(
                            value: true, label: Text('عرض الكل/التواريخ')),
                      ],
                      selected: {SalesCubit.get(context).showWayInvoices},
                      onSelectionChanged: (set) {
                        SalesCubit.get(context).showAllInvoices();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Invoices Body
              if (!SalesCubit.get(context).showWayInvoices)
                Expanded(
                  child: DayInvoices(
                    isToday: true,
                    returnInvoices: false,
                    invoices: SalesCubit.get(context).todayInvoices,
                  ),
                ),
              if (SalesCubit.get(context).showWayInvoices)
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemCount: SalesCubit.get(context).dates.length,
                    itemBuilder: (context, index) => DayInvoicesWidget(
                      date: SalesCubit.get(context).dates[index],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKpiCard(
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
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: color),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
