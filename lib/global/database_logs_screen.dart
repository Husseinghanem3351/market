import 'package:flutter/material.dart';

import 'database.dart';

class DatabaseLogsScreen extends StatefulWidget {
  const DatabaseLogsScreen({super.key});

  @override
  State<DatabaseLogsScreen> createState() => _DatabaseLogsScreenState();
}

class _DatabaseLogsScreenState extends State<DatabaseLogsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 4, vsync: this);
  List<Map<String, Object?>> _logs = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await database.query(
      'user_operations_log',
      orderBy: 'dateAndTime desc',
    );
    if (mounted) setState(() => _logs = rows);
  }

  List<Map<String, Object?>> _forTab(int tab) {
    const groups = [
      ['DELETE'],
      ['EDIT'],
      ['ADD', 'REMOVE'],
      ['OPEN'],
    ];
    return _logs.where((row) {
      final op = '${row['operation']}'.toUpperCase();
      return groups[tab].any(op.startsWith);
    }).toList();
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
          body: TabBarView(
            controller: _tabs,
            children: List.generate(
              4,
              (tab) => RefreshIndicator(
                onRefresh: _load,
                child: ListView.builder(
                  itemCount: _forTab(tab).length,
                  itemBuilder: (context, index) {
                    final row = _forTab(tab)[index];
                    final color = _color('${row['operation']}');
                    return Card(
                      child: ListTile(
                        leading: Icon(Icons.history, color: color),
                        title: Text(
                          '${row['operation']}',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          '${row['details'] ?? ''}\n'
                          'المستخدم: ${row['userName'] ?? ''}\n'
                          'التاريخ والوقت: ${row['dateAndTime'] ?? ''}',
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }
}
