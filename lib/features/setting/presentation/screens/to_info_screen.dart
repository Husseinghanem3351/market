import 'package:flutter/material.dart';
import 'package:market/features/customers/presentation/cubit/cubit.dart';
import 'package:market/features/customers/presentation/screens/customers_screen.dart';
import 'package:market/features/employers/presentation/cubit/cubit.dart';
import 'package:market/features/employers/presentation/screens/users_screen.dart';
import 'package:market/features/payment/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/cubit/cubit.dart';
import 'package:market/features/products/presentation/screens/products.dart';
import 'package:market/features/purchase/presentation/cubit/cubit.dart';
import 'package:market/features/rewards/presentation/cubit/cubit.dart';
import 'package:market/features/rewards/presentation/screens/choose_date.dart';
import 'package:market/features/sales/presentation/cubit/cubit.dart';
import 'package:market/features/setting/presentation/screens/edit_price_screen.dart';
import 'package:market/features/setting/presentation/screens/analytics_dashboard_screen.dart';
import 'package:market/global/global_methods.dart';
import 'package:market/global/use_cases.dart';
import 'package:market/features/setting/presentation/screens/system_logs_screen.dart';

import '../../../products/presentation/screens/merge_products.dart';
import '../../../sales/presentation/screens/invoices.dart';
import 'barren.dart';
import 'copy_database.dart';

class ToInfoScreen extends StatelessWidget {
  const ToInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          title: const Text('لوحة التفاصيل والإدارة الشاملة',
              style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Section: Operations & Sales
              _buildSectionTitle('إدارة المبيعات والعمليات اليومية', Icons.receipt_long, Colors.blue),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                childAspectRatio: 2.3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _buildDashboardModuleCard(
                    title: 'فواتير المبيعات والمرتجعات',
                    subtitle: 'استعراض كافة فواتير المبيعات واليومية والمرتجعات',
                    icon: Icons.receipt,
                    color: Colors.blue,
                    onTap: () {
                      SalesCubit.get(context).getInvoices();
                      SalesCubit.get(context).getReturnInvoices();
                      navigateTo(context, const Invoices());
                    },
                  ),
                  _buildDashboardModuleCard(
                    title: 'حسابات الزبائن والديون',
                    subtitle: 'إدارة سجل الزبائن، تسديد الديون، وكشوفات الحساب',
                    icon: Icons.people_alt,
                    color: Colors.indigo,
                    onTap: () {
                      CustomerCubit.get(context).getCustomers();
                      navigateTo(context, const CustomersScreen());
                    },
                  ),
                  _buildDashboardModuleCard(
                    title: 'سجل المشتريات والشركات',
                    subtitle: 'استعراض المشتريات وحسابات الموردين والشركات',
                    icon: Icons.shopping_bag,
                    color: Colors.teal,
                    onTap: () {
                      PurchasesCubit.get(context).navigateToPurchases(context);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // 2. Section: Inventory & Products
              _buildSectionTitle('إدارة المنتجات والمخزون', Icons.inventory_2, Colors.green),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4,
                childAspectRatio: 2.0,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _buildDashboardModuleCard(
                    title: 'قائمة المنتجات والمخزون',
                    subtitle: 'عرض كافة المواد، التراكيز والباركودات',
                    icon: Icons.inventory,
                    color: Colors.green,
                    onTap: () {
                      ProductsCubit.get(context).getProducts();
                      navigateTo(context, const Products());
                    },
                  ),
                  _buildDashboardModuleCard(
                    title: 'جرد المواد والمخزون',
                    subtitle: 'جرد الكميات الفعلية ومطابقتها مع النظام',
                    icon: Icons.fact_check,
                    color: Colors.amber.shade800,
                    onTap: () async {
                      await ProductsCubit.get(context).getProducts();
                      if (context.mounted) {
                        Barren.barrenProducts = await ProductsCubit.get(context).getBarrenProducts();
                      }
                      if (context.mounted) {
                        navigateTo(
                          context,
                          Barren(
                            nodes: List.generate(
                                Barren.barrenProducts.length, (_) => FocusNode()),
                          ),
                        );
                      }
                    },
                  ),
                  _buildDashboardModuleCard(
                    title: 'دمج وتوحيد المنتجات',
                    subtitle: 'دمج أصناف المنتجات المتكررة بنفس الباركود',
                    icon: Icons.merge_type,
                    color: Colors.deepOrange,
                    onTap: () {
                      navigateTo(context, const UpdateNewProducts());
                    },
                  ),
                  _buildDashboardModuleCard(
                    title: 'تعديل وتحديث الأسعار',
                    subtitle: 'تعديل أسعار الشراء والبيع والنسب المئوية',
                    icon: Icons.price_change,
                    color: Colors.cyan.shade800,
                    onTap: () {
                      ProductsCubit.get(context).getProducts();
                      navigateTo(context, const EditPriceScreen());
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // 3. Section: Financials & Store Administration
              _buildSectionTitle('المالية والإدارة والنسخ الاحتياطي', Icons.account_balance, Colors.purple),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 4,
                childAspectRatio: 2.0,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _buildDashboardModuleCard(
                    title: 'سجل حركات الحذف والتعديل',
                    subtitle: 'عرض العمليات والمستخدم والتوقيت',
                    icon: Icons.history,
                    color: Colors.deepOrange,
                    onTap: () => navigateTo(context, const SystemLogsScreen()),
                  ),
                  _buildDashboardModuleCard(
                    title: 'تقارير الأرباح والمكافآت',
                    subtitle: 'استعراض أرباح اليوم والمواسم والنسب',
                    icon: Icons.trending_up,
                    color: Colors.purple,
                    onTap: () {
                      SystemLogsUseCases.add('OPEN_PROFITS', 'دخول واجهة الأرباح');
                      RewardCubit.get(context).getRewards();
                      navigateTo(context, const ChooseDate());
                    },
                  ),
                  _buildDashboardModuleCard(
                    title: 'لوحة التحليل الإحصائي',
                    subtitle: 'تحليل مالي ومعدلات المبيعات والمخزون',
                    icon: Icons.analytics_outlined,
                    color: Colors.indigoAccent,
                    onTap: () {
                      navigateTo(context, const AnalyticsDashboardScreen());
                    },
                  ),
                  _buildDashboardModuleCard(
                    title: 'مصاريف ومدفوعات المتجر',
                    subtitle: 'تسجيل النفقات والمدفوعات التشغيلية',
                    icon: Icons.payments,
                    color: Colors.red.shade700,
                    onTap: () {
                      PaymentCubit.get(context).navigateToPayments(context);
                    },
                  ),
                  _buildDashboardModuleCard(
                    title: 'معلومات المتجر والمستخدمين',
                    subtitle: 'إدارة بيانات الكادر، الرواتب، وإعدادات المتجر',
                    icon: Icons.store,
                    color: Colors.deepPurple,
                    onTap: () {
                      EmployersCubit.get(context).getUsers();
                      navigateTo(context, const UsersScreen());
                    },
                  ),
                  _buildDashboardModuleCard(
                    title: 'النسخ الاحتياطي للبيانات',
                    subtitle: 'حفظ واسترجاع النسخ الاحتياطية سحابياً ومحلياً',
                    icon: Icons.cloud_sync,
                    color: Colors.blueGrey,
                    onTap: () {
                      ProductsCubit.get(context).getProducts();
                      navigateTo(context, const CopyDatabase());
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDashboardModuleCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
