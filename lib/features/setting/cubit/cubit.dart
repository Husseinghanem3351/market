import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:market/features/setting/cubit/states.dart';
import 'package:market/global/database.dart';
import 'package:market/global/flutter_secure_storage.dart';
import 'package:market/global/use_cases.dart';
import 'package:market/global/widgets/show_toast.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingCubit extends Cubit<SettingStates> {
  SettingCubit() : super(InitSettingStates());

  static SettingCubit get(context) => BlocProvider.of(context);

  Future<bool> uploadDatabaseToSupabase() async {
    try {
      emit(LoadingUploadDatabaseState());
      String dbPath = await getDatabasesPath();
      final dbFile = File(p.join(dbPath, 'green market.db'));
      if (!await dbFile.exists()) {
        if (kDebugMode) {
          print("❌ Database file not found at: ${dbFile.path}");
        }
        emit(ErrorUploadDatabaseState());
        return false;
      }
      WindowsDeviceInfo windowsDeviceInfo = await DeviceInfoPlugin().windowsInfo;
      String deviceId = windowsDeviceInfo.deviceId.replaceAll('-', '');
      deviceId=deviceId.substring(1,deviceId.length-1);
      await Supabase.instance.client.storage.from('databases').upload(
            'backups/$deviceId/green_market.db',
            dbFile,
            fileOptions: const FileOptions(
              contentType: 'application/octet-stream',
              upsert: true,
            ),
          );
      emit(SuccessUploadDatabaseState());
      return true;
    } catch (e) {
      if (kDebugMode) {
        print("❌ Supabase Database Upload Failed: $e");
      }
      emit(ErrorUploadDatabaseState());
      return false;
    }
  }

  Future<bool> saveLocalBackup(BuildContext context) async {
    try {
      String dbPath = await getDatabasesPath();
      final dbFile = File(p.join(dbPath, 'green market.db'));
      if (!await dbFile.exists()) {
        throw Exception("Database not found");
      }

      String? selectedDirectory =
          await SecureStorage.readValue('backup_path') ??
              await FilePicker.platform.getDirectoryPath();

      if (selectedDirectory != null) {
        await SecureStorage.writeValue(
            key: 'backup_path', value: selectedDirectory);
        final backupPath = p.join(selectedDirectory, 'backup.db');
        await dbFile.copy(backupPath);
        if (context.mounted) {
          showToast(
            context: context,
            msg: 'تم حفظ نسخة احتياطية محلية بنجاح',
            color: Colors.green,
          );
        }
        return true;
      }
    } catch (e) {
      if (context.mounted) {
        showToast(
          context: context,
          msg: 'لم يتم حفظ نسخة احتياطية محلية',
          color: Colors.red,
        );
      }
    }
    return false;
  }

  Future<void> backupDatabase(BuildContext context) async {
    bool uploaded = await uploadDatabaseToSupabase();
    if (uploaded && context.mounted) {
      showToast(
        context: context,
        msg: 'تم رفع النسخة الاحتياطية للسحابة بنجاح',
        color: Colors.green,
      );
      await saveLocalBackup(context);
    } else if (context.mounted) {
      showToast(
        context: context,
        msg: 'تعذر رفع النسخة الاحتياطية للسحابة',
        color: Colors.red,
      );
    }
  }

  Future<void> restoreDatabase(context) async {
    try {
      emit(LoadingUploadDatabaseState());
      File? backupFile;

      final backupFolderPath = await SecureStorage.readValue('backup_path');
      if (backupFolderPath != null) {
        final savedFile = File(p.join(backupFolderPath, 'backup.db'));
        if (await savedFile.exists()) {
          backupFile = savedFile;
        }
      }

      if (backupFile == null || !await backupFile.exists()) {
        FilePickerResult? result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['db'],
        );
        if (result != null && result.files.single.path != null) {
          backupFile = File(result.files.single.path!);
        }
      }

      if (backupFile == null || !await backupFile.exists()) {
        throw Exception("No backup file selected or found");
      }

      final dbPath = await getDatabasesPath();
      final dbFile = File(p.join(dbPath, 'green market.db'));

      await database.close();
      await dbFile.writeAsBytes(await backupFile.readAsBytes());
      await createDatabase();

      if (context.mounted) {
        showToast(
          context: context,
          msg: 'تم استعادة نسخة احتياطية عن البيانات بنجاح',
          color: Colors.green,
        );
      }
      emit(SuccessUploadDatabaseState());
    } catch (e) {
      if (context.mounted) {
        showToast(
          context: context,
          msg: 'لم يتم استعادة نسخة احتياطية عن البيانات',
          color: Colors.red,
        );
      }
      print(e);
      emit(ErrorUploadDatabaseState());
    }
  }

  Future<void> editCurrency(double percentage) async {
    RewardsUseCase.editCurrencyRewardUseCase(percentage);
  }
}
