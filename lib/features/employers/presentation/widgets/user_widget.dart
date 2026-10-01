import 'package:flutter/material.dart';
import 'package:market/features/employers/presentation/cubit/cubit.dart';
import 'package:market/features/employers/presentation/screens/details.dart';
import 'package:market/features/employers/presentation/screens/edit_user.dart';
import 'package:market/global/global_methods.dart';

import '../../data/models/employer_model.dart';

class UserWidget extends StatelessWidget {
  const UserWidget({super.key, required this.employerModel});

  final EmployerModel employerModel;

  @override
  Widget build(BuildContext context) {
    final bool isAdmin = employerModel.position == 'admin';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Card(
        elevation: 2,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onDoubleTap: () {
            navigateTo(context, Details(user: employerModel.username));
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Avatar Circle
                CircleAvatar(
                  radius: 26,
                  backgroundColor:
                      isAdmin ? Colors.deepPurple.shade100 : Colors.teal.shade100,
                  child: Icon(
                    isAdmin ? Icons.admin_panel_settings : Icons.person,
                    color: isAdmin ? Colors.deepPurple : Colors.teal,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),

                // User Basic Info & Role Badge
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            employerModel.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: isAdmin
                                  ? Colors.deepPurple.shade50
                                  : Colors.teal.shade50,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: isAdmin
                                    ? Colors.deepPurple.shade200
                                    : Colors.teal.shade200,
                              ),
                            ),
                            child: Text(
                              isAdmin ? 'مدير النظام' : 'كاشير / موظف',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color:
                                    isAdmin ? Colors.deepPurple : Colors.teal,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'اسم المستخدم: ${employerModel.username}',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),

                // Financial & Goal Stats
                Expanded(
                  flex: 4,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildInfoColumn(
                          'الراتب الشهري', '${employerModel.salary} ل.س', Icons.payments),
                      _buildInfoColumn(
                          'هدف المبيعات', '${employerModel.goalAmount} ل.س', Icons.flag),
                      _buildInfoColumn(
                          'كلمة السر', employerModel.password, Icons.key_outlined),
                    ],
                  ),
                ),

                // Action Buttons
                Row(
                  children: [
                    IconButton(
                      tooltip: 'تعديل بيانات المستخدم',
                      onPressed: () {
                        navigateTo(
                            context, EditUser(employerModel: employerModel));
                      },
                      icon: const Icon(Icons.edit, color: Colors.blue),
                    ),
                    if (!isAdmin)
                      IconButton(
                        tooltip: 'حذف المستخدم',
                        onPressed: () {
                          EmployersCubit.get(context).deleteEmployer(
                            employerModel.id!,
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
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: Colors.grey.shade600),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
