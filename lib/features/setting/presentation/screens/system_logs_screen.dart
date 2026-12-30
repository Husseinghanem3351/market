import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/setting/cubit/system_logs_cubit.dart';
import 'package:market/features/setting/cubit/system_logs_states.dart';
import 'package:market/features/setting/domain/entities/system_log_entity.dart';

class SystemLogsScreen extends StatelessWidget {
  const SystemLogsScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => SystemLogsCubit()..load(),
        child: const _DatabaseLogsView(),
      );
}

class _DatabaseLogsView extends StatefulWidget {
  const _DatabaseLogsView();

  @override
  State<_DatabaseLogsView> createState() => _DatabaseLogsViewState();
}

class _DatabaseLogsViewState extends State<_DatabaseLogsView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 4, vsync: this);

  List<SystemLogEntity> _forTab(List<SystemLogEntity> logs, int tab) {
    const groups = [
      ['DELETE'],
      ['EDIT'],
      ['ADD', 'REMOVE'],
      ['OPEN'],
    ];
    return logs
        .where((entry) => groups[tab]
            .any((prefix) => entry.operation.toUpperCase().startsWith(prefix)))
        .toList();
  }

  Color _color(String operation) {
    final op = operation.toUpperCase();
    if (op.startsWith('DELETE')) return Colors.red;
    if (op.startsWith('EDIT')) return Colors.orange.shade800;
    if (op.startsWith('ADD') || op.startsWith('REMOVE')) return Colors.teal;
    return Colors.indigo;
  }

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('سجل حركات الحذف والتعديل'),
            bottom: TabBar(
              controller: _tabs,
              tabs: const [
                Tab(text: 'الحذف'),
                Tab(text: 'التعديل'),
                Tab(text: 'المنتجات'),
                Tab(text: 'الدخول'),
              ],
            ),
          ),
          body: BlocBuilder<SystemLogsCubit, SystemLogsState>(
            builder: (context, state) {
              if (state is SystemLogsLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is! SystemLogsLoaded) {
                return Center(
                  child: TextButton(
                    onPressed: () => context.read<SystemLogsCubit>().load(),
                    child: const Text('تعذر تحميل السجل، أعد المحاولة'),
                  ),
                );
              }
              return TabBarView(
                controller: _tabs,
                children: List.generate(4, (tab) {
                  final entries = _forTab(state.entries, tab);
                  return RefreshIndicator(
                    onRefresh: context.read<SystemLogsCubit>().load,
                    child: ListView.builder(
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        final color = _color(entry.operation);
                        return Card(
                          child: ListTile(
                            leading: Icon(Icons.history, color: color),
                            title: Text(
                              entry.operation,
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '${entry.details}\n'
                              'المستخدم: ${entry.userName}\n'
                              'التاريخ والوقت: ${entry.dateAndTime}',
                            ),
                            isThreeLine: true,
                          ),
                        );
                      },
                    ),
                  );
                }),
              );
            },
          ),
        ),
      );

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }
}
