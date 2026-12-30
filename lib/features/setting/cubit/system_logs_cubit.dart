import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/core/di/injection_container.dart';
import 'package:market/features/setting/cubit/system_logs_states.dart';
import 'package:market/features/setting/domain/repositories/system_logs_repository.dart';
import 'package:market/features/setting/domain/use_cases/get_system_logs_use_case.dart';

class SystemLogsCubit extends Cubit<SystemLogsState> {
  SystemLogsCubit() : super(SystemLogsLoading());

  Future<void> load() async {
    emit(SystemLogsLoading());
    try {
      emit(SystemLogsLoaded(await GetSystemLogsUseCase(
        sl<SystemLogsRepository>(),
      )()));
    } catch (_) {
      emit(SystemLogsFailed());
    }
  }
}
