import '../entities/system_log_entity.dart';
import '../repositories/system_logs_repository.dart';

class AddSystemLogUseCase {
  const AddSystemLogUseCase(this.repository);

  final SystemLogsRepository repository;

  Future<void> call({
    required String operation,
    required String details,
    required String userName,
  }) =>
      repository.add(SystemLogEntity(
        operation: operation,
        details: details,
        userName: userName,
        dateAndTime: DateTime.now().toIso8601String(),
      ));
}
