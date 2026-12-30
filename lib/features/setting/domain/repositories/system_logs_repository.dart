import '../entities/system_log_entity.dart';

abstract class SystemLogsRepository {
  Future<void> add(SystemLogEntity entry);
  Future<List<SystemLogEntity>> getAll();
}
