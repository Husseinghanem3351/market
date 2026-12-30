import 'package:market/features/setting/data/data_sources/system_logs_local_data_source.dart';
import 'package:market/features/setting/domain/entities/system_log_entity.dart';
import 'package:market/features/setting/domain/repositories/system_logs_repository.dart';

class SystemLogsRepositoryImplementation implements SystemLogsRepository {
  SystemLogsRepositoryImplementation(this.localDataSource);

  final SystemLogsLocalDataSource localDataSource;

  @override
  Future<void> add(SystemLogEntity entry) => localDataSource.add(entry);

  @override
  Future<List<SystemLogEntity>> getAll() => localDataSource.getAll();
}
