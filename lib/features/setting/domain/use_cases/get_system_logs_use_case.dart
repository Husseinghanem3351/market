import '../entities/system_log_entity.dart';
import '../repositories/system_logs_repository.dart';

class GetSystemLogsUseCase {
  const GetSystemLogsUseCase(this.repository);

  final SystemLogsRepository repository;

  Future<List<SystemLogEntity>> call() => repository.getAll();
}
