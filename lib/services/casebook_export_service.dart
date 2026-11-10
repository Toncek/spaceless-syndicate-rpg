import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'srs_casebook_service.dart';

final casebookExportServiceProvider = Provider<CasebookExportService>((ref) {
  return CasebookExportService();
});

class CasebookExportService {
  static const int currentVersion = 1;
  static const String _salt = 'spaceless_syndicate_backup'; // A simple salt

  /// Serializes the list of CasebookWordEntry to a JSON string with an embedded checksum.
  String exportBackup(List<CasebookWordEntry> entries) {
    final payloadMap = {
      'version': currentVersion,
      'timestamp': DateTime.now().toIso8601String(),
      'entries': entries.map((e) => e.toJson()).toList(),
    };

    final payloadJsonStr = jsonEncode(payloadMap);
    final checksum = _generateChecksum(payloadJsonStr);

    final backupMap = {
      'payload_str': payloadJsonStr,
      'checksum': checksum,
    };

    return jsonEncode(backupMap);
  }

  /// Parses a backup JSON string, verifies its integrity, and returns the entries.
  /// Throws FormatException if invalid or tampered.
  List<CasebookWordEntry> importBackup(String backupJson) {
    Map<String, dynamic> backupMap;
    try {
      backupMap = jsonDecode(backupJson) as Map<String, dynamic>;
    } catch (e) {
      throw const FormatException('Invalid backup format: Not valid JSON.');
    }

    if (!backupMap.containsKey('payload_str') || !backupMap.containsKey('checksum')) {
      throw const FormatException('Invalid backup format: Missing payload or checksum.');
    }

    final payloadStr = backupMap['payload_str'] as String;
    final expectedChecksum = backupMap['checksum'] as String;

    final actualChecksum = _generateChecksum(payloadStr);

    if (actualChecksum != expectedChecksum) {
      throw const FormatException('Backup integrity check failed: Tampering or corruption detected.');
    }

    Map<String, dynamic> payloadMap;
    try {
      payloadMap = jsonDecode(payloadStr) as Map<String, dynamic>;
    } catch (e) {
      throw const FormatException('Invalid backup format: Not valid JSON in payload.');
    }

    int version = (payloadMap['version'] as num?)?.toInt() ?? 1;
    final entriesList = payloadMap['entries'] as List<dynamic>?;
    
    if (entriesList == null) {
      throw const FormatException('Invalid backup payload: Missing entries.');
    }

    final entries = entriesList.map((e) => CasebookWordEntry.fromJson(e as Map<String, dynamic>)).toList();

    return _migrateEntries(entries, version);
  }

  String _generateChecksum(String data) {
    final bytes = utf8.encode(data + _salt);
    // Simple Adler-32 implementation for integrity since we can't use crypto package
    int a = 1;
    int b = 0;
    for (int i = 0; i < bytes.length; i++) {
      a = (a + bytes[i]) % 65521;
      b = (b + a) % 65521;
    }
    return ((b << 16) | a).toRadixString(16);
  }

  List<CasebookWordEntry> _migrateEntries(List<CasebookWordEntry> entries, int fromVersion) {
    // Implement version migrations here when we have v2+
    // Example:
    // if (fromVersion == 1) {
    //   for (var entry in entries) { ... }
    //   fromVersion = 2;
    // }
    return entries;
  }
}
