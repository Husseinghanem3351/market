import 'package:flutter/material.dart';
import 'package:market/features/setting/presentation/screens/edit_currency.dart';
import 'package:market/features/setting/presentation/screens/edit_dollar_price.dart';
import 'package:market/features/setting/presentation/screens/edit_price_with_percentage.dart';
import 'package:market/global/global_methods.dart';

class EditPriceScreen extends StatelessWidget {
  const EditPriceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey.shade100,
        appBar: AppBar(
          title: const Text('مركز إدارة وتعديل الأسعار',
              style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.cyan.shade800, Colors.teal.shade700],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.cyan.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: const Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.price_change, color: Colors.white, size: 32),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'تعديل أسعار المنتجات والعملات',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'اختر آلية التعديل المطلوبة لزيادة أو تنقيص الأسعار أو مواكبة أسعار الصرف',
                            style: TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              const Text(
                'خيارات خوارزميات التعديل',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Action Cards Grid
              Expanded(
                child: GridView.count(
                  crossAxisCount: 3,
                  childAspectRatio: 1.8,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    // 1. Edit by Percentage
                    _buildOptionCard(
                      context: context,
                      title: 'تعديل الأسعار بالنسبة المئوية',
                      subtitle:
                          'رفع أو خفض أسعار جميع المنتجات أو فئات محددة بنسبة مئوية ثابتة (%)',
                      icon: Icons.percent,
                      color: Colors.blue,
                      onTap: () {
                        navigateTo(context, const EditPriceWithPercentage());
                      },
                    ),

                    // 2. Edit by Dollar Exchange Rate
                    _buildOptionCard(
                      context: context,
                      title: 'تعديل الأسعار حسب سعر الدولار',
                      subtitle:
                          'تعديل أسعار المواد المسعرة بالدولار فورياً بحسب سعر الصرف الجديد',
                      icon: Icons.attach_money,
                      color: Colors.green,
                      onTap: () {
                        navigateTo(context, const EditDollarPrice());
                      },
                    ),

                    // 3. Edit Global Currency Scaling
                    _buildOptionCard(
                      context: context,
                      title: 'تعديل القيم والعملة المتداولة',
                      subtitle:
                          'تغيير قيمة العملة ومضاعفة كافة مبالغ المتجر والديون بنفس النسبة المئوية',
                      icon: Icons.currency_exchange,
                      color: Colors.purple,
                      onTap: () {
                        navigateTo(context, const EditCurrency());
                      },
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

  Widget _buildOptionCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
