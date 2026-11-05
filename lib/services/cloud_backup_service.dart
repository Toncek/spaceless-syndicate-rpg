import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cloud_backup_model.dart';
import 'google_auth_service.dart';

final cloudBackupServiceProvider = Provider<CloudBackupService>((ref) {
  return CloudBackupService(ref.watch(googleAuthServiceProvider));
});

class CloudBackupService {
  final GoogleAuthService _authService;
  static const String _backupFileName = 'spaceless_syndicate_backup.json';
  static const String _lastBackupKey = 'last_backup_timestamp';

  CloudBackupService(this._authService);

  Future<DateTime?> getLastBackupTime() async {
    final prefs = await SharedPreferences.getInstance();
    final timestamp = prefs.getString(_lastBackupKey);
    if (timestamp != null) {
      return DateTime.tryParse(timestamp);
    }
    return null;
  }

  Future<void> _setLastBackupTime(DateTime time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastBackupKey, time.toIso8601String());
  }

  Future<bool> backupToDrive(CloudBackupModel model) async {
    final client = await _authService.getAuthenticatedClient();
    if (client == null) return false;

    try {
      final driveApi = drive.DriveApi(client);
      
      // Check if file already exists in appDataFolder
      final fileList = await driveApi.files.list(
        spaces: 'appDataFolder',
        q: "name = '$_backupFileName'",
      );

      final existingFile = fileList.files?.isNotEmpty == true ? fileList.files!.first : null;
      
      final content = jsonEncode(model.toJson());
      final media = drive.Media(
        Stream.value(utf8.encode(content)),
        utf8.encode(content).length,
      );

      if (existingFile != null) {
        // Update existing file
        await driveApi.files.update(
          drive.File(),
          existingFile.id!,
          uploadMedia: media,
        );
      } else {
        // Create new file
        final newFile = drive.File()
          ..name = _backupFileName
          ..parents = ['appDataFolder'];
        await driveApi.files.create(
          newFile,
          uploadMedia: media,
        );
      }

      await _setLastBackupTime(model.timestamp);
      return true;
    } catch (e) {
      debugPrint('Backup failed: $e');
      return false;
    }
  }

  Future<CloudBackupModel?> restoreFromDrive() async {
    final client = await _authService.getAuthenticatedClient();
    if (client == null) return null;

    try {
      final driveApi = drive.DriveApi(client);
      
      final fileList = await driveApi.files.list(
        spaces: 'appDataFolder',
        q: "name = '$_backupFileName'",
      );

      if (fileList.files == null || fileList.files!.isEmpty) {
        return null;
      }

      final fileId = fileList.files!.first.id!;
      final drive.Media media = await driveApi.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as drive.Media;

      final List<int> dataStore = [];
      await for (var data in media.stream) {
        dataStore.addAll(data);
      }
      
      final String content = utf8.decode(dataStore);
      final json = jsonDecode(content);
      
      final model = CloudBackupModel.fromJson(json);
      await _setLastBackupTime(model.timestamp);
      
      return model;
    } catch (e) {
      debugPrint('Restore failed: $e');
      return null;
    }
  }
}
