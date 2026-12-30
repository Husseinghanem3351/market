import 'database.dart';
import 'global.dart';

Future<void> insertSystemLog(String operation, [String details = '']) async {
  await database.insert('user_operations_log', {
    'operation': operation,
    'details': details,
    'userName': currentUserName,
    'dateAndTime': DateTime.now().toIso8601String(),
  });
}
