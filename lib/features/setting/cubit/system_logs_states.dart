import 'package:market/features/setting/domain/entities/system_log_entity.dart';

abstract class SystemLogsState {}

class SystemLogsLoading extends SystemLogsState {}

class SystemLogsLoaded extends SystemLogsState {
  SystemLogsLoaded(this.entries);
  final List<SystemLogEntity> entries;
}

class SystemLogsFailed extends SystemLogsState {}
