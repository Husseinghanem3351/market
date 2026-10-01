import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/employers/presentation/cubit/cubit.dart';
import 'package:market/features/employers/presentation/cubit/states.dart';
import 'package:market/features/employers/presentation/screens/add_user.dart';
import 'package:market/features/employers/presentation/widgets/user_widget.dart';
import 'package:market/features/setting/presentation/screens/specify_minimum_price.dart';
import 'package:market/global/global_methods.dart';
import '../../../../global/widgets/default_button.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EmployersCubit, EmployersStates>(
      builder: (BuildContext context, EmployersStates state) {
        final employers = EmployersCubit.get(context).employers;
        final int totalUsers = employers.length;
        final double totalSalary = employers.fold<double>(
            0.0, (sum, item) => sum + (item.salary ?? 0.0));
        final int adminCount =
            employers.where((e) => e.position == 'admin').length;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('معلومات المتجر والمستخدمين',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              actions: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: DefaultButton(
                    color: Colors.deepPurple,
                    onPressed: () {
                      navigateTo(context, const AddUser());
                    },
                    textBtn: 'إضافة مستخدم جديد',
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                // 1. Summary Statistics Header
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Row(
                    children: [
                      _buildStatCard(
                        'إجمالي الموظفين',
                        '$totalUsers مستخدم',
                        Icons.people,
                        Colors.blue,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        'إجمالي الرواتب الشهرية',
                        '$totalSalary ل.س',
                        Icons.account_balance_wallet,
                        Colors.green,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        'المدراء / الكاشير',
                        '$adminCount مدير / ${totalUsers - adminCount} كاشير',
                        Icons.admin_panel_settings,
                        Colors.purple,
                      ),
                    ],
                  ),
                ),

                // 2. Users List
                Expanded(
                  child: employers.isEmpty
                      ? const Center(child: Text('لا يوجد مستخدمين مسجلين'))
                      : ListView.builder(
                          itemCount: employers.length,
                          itemBuilder: (context, index) => UserWidget(
                            employerModel: employers[index],
                          ),
                        ),
                ),

                // 3. Store Settings Bottom Bar Card
                Card(
                  margin: const EdgeInsets.all(12),
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.settings, color: Colors.deepPurple, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'إعدادات المتجر العامة',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildSettingButton(
                                context: context,
                                icon: Icons.store,
                                label: 'تغيير اسم المحل',
                                color: Colors.indigo,
                                onTap: () => storeMarketName(context, true),
                              ),
                              const SizedBox(width: 8),
                              _buildSettingButton(
                                context: context,
                                icon: Icons.phone,
                                label: 'تغيير رقم المحل',
                                color: Colors.teal,
                                onTap: () => storeMarketNumber(context, true),
                              ),
                              const SizedBox(width: 8),
                              _buildSettingButton(
                                context: context,
                                icon: Icons.shopping_bag_outlined,
                                label: 'أقل كمية للطلب',
                                color: Colors.amber.shade800,
                                onTap: () => storeMinimumQuantity(context, true),
                              ),
                              const SizedBox(width: 8),
                              _buildSettingButton(
                                context: context,
                                icon: Icons.folder_special,
                                label: 'مكان النسخ الاحتياطي',
                                color: Colors.blueGrey,
                                onTap: () => storeBackUpPath(context),
                              ),
                              const SizedBox(width: 8),
                              _buildSettingButton(
                                context: context,
                                icon: Icons.price_change,
                                label: 'أصغر فئة نقدية',
                                color: Colors.deepOrange,
                                onTap: () => storeMinimumPrice(context, true),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      listener: (context, state) {},
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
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
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                      fontSize: 14,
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

  Widget _buildSettingButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.1),
        foregroundColor: color,
        elevation: 0,
        side: BorderSide(color: color.withValues(alpha: 0.3)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
