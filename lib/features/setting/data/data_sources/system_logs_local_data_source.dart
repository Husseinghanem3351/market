import 'package:market/features/setting/domain/entities/system_log_entity.dart';
import 'package:market/global/database.dart';

abstract class SystemLogsLocalDataSource {
  Future<void> add(SystemLogEntity entry);
  Future<List<SystemLogEntity>> getAll();
}

class SystemLogsLocalDataSourceImplementation
    implements SystemLogsLocalDataSource {
  @override
  Future<void> add(SystemLogEntity entry) async {
    await database.insert('user_operations_log', {
      'operation': entry.operation,
      'details': entry.details,
      'userName': entry.userName,
      'dateAndTime': entry.dateAndTime,
    });
  }

  @override
  Future<List<SystemLogEntity>> getAll() async {
    final rows = await database.query(
      'user_operations_log',
      orderBy: 'dateAndTime desc',
    );
    return rows
        .map((row) => SystemLogEntity(
              id: row['id'] as int?,
              operation: row['operation'] as String? ?? '',
              details: row['details'] as String? ?? '',
              userName: row['userName'] as String? ?? '',
              dateAndTime: row['dateAndTime'] as String? ?? '',
            ))
        .toList();
  }
}
