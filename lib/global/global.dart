import 'package:market/core/config/app_config.dart';

bool isUserAdmin = true;
late bool isValidate;
late String messageKey;
DateTime? startDateTime;
double sales = 0;
double purchases = 0;
double? minimumPrice;
late String currentUserName;

String get apiKey => AppConfig.supabaseAnonKey;
String get url => AppConfig.supabaseUrl;

String? marketName;
String? marketNumber;
double? minimumQuantity;

class ServerException implements Exception {}

class UnknownException implements Exception {
  final String message;
  UnknownException(this.message);
}
