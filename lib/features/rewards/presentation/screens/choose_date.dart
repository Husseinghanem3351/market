import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/rewards/presentation/cubit/cubit.dart';
import 'package:market/features/rewards/presentation/cubit/states.dart';

class ChooseDate extends StatelessWidget {
  const ChooseDate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RewardCubit, RewardStates>(
      builder: (context, state) {
        final currentType = RewardCubit.get(context).type;
        final labels = RewardCubit.get(context).labels;

        return Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('تقارير الأرباح والمواسم',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            body: Column(
              children: [
                // Segmented Tab Selector Header
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.purple.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.purple.shade100),
                    ),
                    child: Row(
                      children: [
                        _buildTabButton(
                          context: context,
                          type: 'daily',
                          label: 'الأرباح اليومية',
                          icon: Icons.today,
                          isSelected: currentType == 'daily',
                        ),
                        _buildTabButton(
                          context: context,
                          type: 'monthly',
                          label: 'الأرباح الشهرية',
                          icon: Icons.calendar_month,
                          isSelected: currentType == 'monthly',
                        ),
                        _buildTabButton(
                          context: context,
                          type: 'annually',
                          label: 'الأرباح السنوية',
                          icon: Icons.calendar_today,
                          isSelected: currentType == 'annually',
                        ),
                      ],
                    ),
                  ),
                ),

                // Labels Date List
                Expanded(
                  child: labels.isEmpty
                      ? const Center(child: Text('لا يوجد بيانات أرباح مسجلة'))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: labels.length,
                          itemBuilder: (context, index) {
                            final label = labels[index];
                            return Card(
                              elevation: 2,
                              margin: const EdgeInsets.only(bottom: 8),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.purple.shade100,
                                  child: const Icon(Icons.analytics_outlined,
                                      color: Colors.purple),
                                ),
                                title: Text(
                                  label,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15),
                                ),
                                subtitle: Text(
                                  currentType == 'daily'
                                      ? 'تقرير أرباح اليوم $label'
                                      : currentType == 'monthly'
                                          ? 'تقرير أرباح شهر $label'
                                          : 'تقرير أرباح سنة $label',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                trailing: const Icon(Icons.arrow_forward_ios,
                                    size: 16, color: Colors.purple),
                                onTap: () {
                                  if (currentType == 'daily') {
                                    RewardCubit.get(context)
                                        .calculateDaysReward(context, label);
                                  } else if (currentType == 'monthly') {
                                    RewardCubit.get(context)
                                        .calculateMonthsReward(context, label);
                                  } else {
                                    RewardCubit.get(context)
                                        .calculateYearsReward(context, label);
                                  }
                                },
                              ),
                            );
                          },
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

  Widget _buildTabButton({
    required BuildContext context,
    required String type,
    required String label,
    required IconData icon,
    required bool isSelected,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          RewardCubit.get(context).changeType(type);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.purple : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 18, color: isSelected ? Colors.white : Colors.purple),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : Colors.purple,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
