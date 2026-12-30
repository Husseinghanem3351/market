import 'package:flutter/material.dart';
import 'package:market/features/customers/presentation/cubit/cubit.dart';
import 'package:market/features/employers/presentation/screens/users_screen.dart';
import 'package:market/features/purchase/presentation/screens/add_existing_products.dart';
import 'package:market/features/sales/presentation/screens/sales.dart';
import 'package:market/features/sales/presentation/screens/sales_return.dart';
import 'package:market/features/setting/presentation/screens/to_info_screen.dart';
import 'package:market/global/global.dart';
import 'package:market/global/global_methods.dart';
import 'package:market/global/use_cases.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.customerId});

  final int? customerId;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          elevation: 1,
          title: Row(
            children: [
              const Icon(Icons.storefront, color: Colors.deepPurple, size: 28),
              const SizedBox(width: 8),
              Text(
                marketName ?? 'متجر الماركت التجاري',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ],
          ),
          actions: [
            if (isUserAdmin)
              _buildHeaderAction(
                context: context,
                icon: Icons.dashboard_outlined,
                label: 'التفاصيل والتقارير',
                onTap: () => navigateTo(context, const ToInfoScreen()),
              ),
            if (isUserAdmin)
              _buildHeaderAction(
                context: context,
                icon: Icons.people_outline,
                label: 'المستخدمين',
                onTap: () => navigateTo(context, const UsersScreen()),
              ),
            if (isUserAdmin)
              _buildHeaderAction(
                context: context,
                icon: Icons.add_business_outlined,
                label: 'إضافة منتج لشراء',
                onTap: () => navigateTo(context, const AddExistingProduct()),
              ),
            const SizedBox(width: 8),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.deepPurple.shade700, Colors.indigo.shade600],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepPurple.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'مرحباً بك في نظام الكاشير والمبيعات',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'المستخدم الحالي: $currentUserName | الصلاحية: ${isUserAdmin ? "مدير النظام" : "كاشير"}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const Icon(
                      Icons.point_of_sale,
                      color: Colors.white24,
                      size: 64,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              const Text(
                'محطات العمل الرئيسية',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Main POS Action Cards
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  childAspectRatio: 2.2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    // 1. Sales Terminal (نقطة بيع)
                    _buildPosCard(
                      context: context,
                      title: 'نقطة بيع الكاشير (Sales Terminal)',
                      subtitle:
                          'إنشاء فاتورة مبيعات جديدة، مسح الباركود، وحساب الديون',
                      icon: Icons.shopping_cart_checkout,
                      gradientColors: [const Color(0xFF059669), Colors.teal.shade600],
                      onTap: () {
                        SystemLogsUseCases.add('OPEN_INVOICES', 'دخول واجهة فواتير المبيعات');
                        if (CustomerCubit.get(context).currentCustomer !=
                            null) {
                          CustomerCubit.get(context).selectCustomer(
                              CustomerCubit.get(context).currentCustomer,
                              context);
                        }
                        navigateTo(context, SalesScreen(customerId: customerId));
                      },
                    ),

                    // 2. Sales Returns Terminal (نقطة مرتجع)
                    _buildPosCard(
                      context: context,
                      title: 'نقطة مرتجع المبيعات (Sales Returns)',
                      subtitle:
                          'إعادة واسترجاع المواد، خصم الفواتير وتعديل المخزون',
                      icon: Icons.settings_backup_restore,
                      gradientColors: [Colors.red.shade700, Colors.deepOrange.shade600],
                      onTap: () {
                        navigateTo(context, const SalesReturn());
                      },
                    ),

                    // 3. Add Existing Product for Purchase
                    if (isUserAdmin)
                      _buildPosCard(
                        context: context,
                        title: 'إضافة منتجات للمشتريات',
                        subtitle:
                            'تسجيل مشتريات جديدة للشركات والمنتجات المتاحة',
                        icon: Icons.add_shopping_cart,
                        gradientColors: [Colors.indigo.shade700, Colors.blue.shade600],
                        onTap: () {
                          navigateTo(context, const AddExistingProduct());
                        },
                      ),

                    // 4. Control Panel Hub
                    if (isUserAdmin)
                      _buildPosCard(
                        context: context,
                        title: 'لوحة التحكم والتقارير الشاملة',
                        subtitle:
                            'استعراض الفواتير، الأرباح، المخزون، والنسخ الاحتياطي',
                        icon: Icons.space_dashboard,
                        gradientColors: [Colors.purple.shade700, Colors.deepPurple.shade600],
                        onTap: () {
                          navigateTo(context, const ToInfoScreen());
                        },
                      ),
                  ],
                ),
              ),

              // Footer Status Bar
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.check_circle,
                            color: Colors.green, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'نظام الماركت يعمل بنجاح | قاعدة البيانات محلية ومؤمنة سحابياً',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade700),
                        ),
                      ],
                    ),
                    Text(
                      DateTime.now().toString().substring(0, 10),
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade700),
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

  Widget _buildHeaderAction({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildPosCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                child: Icon(icon, color: Colors.white, size: 36),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_back_ios_new,
                  color: Colors.white70, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
