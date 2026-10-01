import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/setting/cubit/cubit.dart';
import 'package:market/features/setting/cubit/states.dart';

class CopyDatabase extends StatelessWidget {
  const CopyDatabase({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<SettingCubit, SettingStates>(
        listener: (context, state) {},
        builder: (context, state) {
          final bool isLoading = state is LoadingUploadDatabaseState;

          return Scaffold(
            backgroundColor: Colors.grey.shade100,
            appBar: AppBar(
              title: const Text('مركز إدارة والنسخ الاحتياطي لقواعد البيانات',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            body: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Security Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blueGrey.shade800, Colors.blueGrey.shade600],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blueGrey.withValues(alpha: 0.2),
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
                          child: Icon(Icons.cloud_sync,
                              color: Colors.white, size: 32),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'النسخ الاحتياطي التلقائي والأمان السحابي',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'يتم رفع النسخة الاحتياطية لسحابة Supabase تلقائياً عند إغلاق التطبيق لحماية بياناتك من الضياع',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20.0),
                      child: Center(
                        child: Column(
                          children: [
                            CircularProgressIndicator(color: Colors.deepPurple),
                            SizedBox(height: 12),
                            Text('جاري معالجة قاعدة البيانات... يرجى الانتظار'),
                          ],
                        ),
                      ),
                    ),

                  // Action Cards Grid
                  Expanded(
                    child: Row(
                      children: [
                        // 1. Create Backup Card
                        Expanded(
                          child: _buildBackupCard(
                            context: context,
                            title: 'إنشاء ورفع نسخة احتياطية الآن',
                            subtitle:
                                'رفع النسخة الاحتياطية الحالية لسحابة Supabase وحفظ نسخة محلية على جهازك',
                            icon: Icons.cloud_upload_outlined,
                            color: Colors.teal.shade700,
                            buttonText: 'حفظ ورفع نسخة احتياطية',
                            onTap: () {
                              SettingCubit.get(context).backupDatabase(context);
                            },
                          ),
                        ),
                        const SizedBox(width: 20),

                        // 2. Restore Backup Card
                        Expanded(
                          child: _buildBackupCard(
                            context: context,
                            title: 'استعادة نسخة احتياطية سابقة',
                            subtitle:
                                'استرجاع واستبدال البيانات الحالية بنسخة احتياطية محددة سابقاً',
                            icon: Icons.settings_backup_restore,
                            color: Colors.indigo.shade700,
                            buttonText: 'استعادة نسخة احتياطية',
                            onTap: () {
                              SettingCubit.get(context).restoreDatabase(context);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBackupCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String buttonText,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: color.withValues(alpha: 0.15),
              child: Icon(icon, color: color, size: 40),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: onTap,
                icon: const Icon(Icons.touch_app, size: 20),
                label: Text(buttonText,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
