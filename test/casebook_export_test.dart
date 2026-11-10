import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:spaceless_syndicate_rpg/services/casebook_export_service.dart';
import 'package:spaceless_syndicate_rpg/services/srs_casebook_service.dart';

void main() {
  late CasebookExportService exportService;

  setUp(() {
    exportService = CasebookExportService();
  });

  group('CasebookExportService Tests', () {
    test('Serializes Casebook entries with integrity checksum and successfully imports', () {
      final entries = [
        CasebookWordEntry(
          wordId: 'w1',
          th: 'test',
          confirmedEn: 'test',
        ),
      ];

      final backupJson = exportService.exportBackup(entries);
      expect(backupJson, isNotEmpty);

      final importedEntries = exportService.importBackup(backupJson);
      expect(importedEntries.length, 1);
      expect(importedEntries.first.wordId, 'w1');
    });

    test('Validates imported backup against tampering or corruption', () {
      final entries = [
        CasebookWordEntry(
          wordId: 'w1',
          th: 'test',
          confirmedEn: 'test',
        ),
      ];

      final backupJson = exportService.exportBackup(entries);
      final Map<String, dynamic> backupMap = jsonDecode(backupJson);

      // Tamper with the payload string
      final String originalPayloadStr = backupMap['payload_str'] as String;
      final Map<String, dynamic> tamperedPayload = jsonDecode(originalPayloadStr);
      final List<dynamic> tamperedEntries = List.from(tamperedPayload['entries'] as List);
      tamperedEntries[0]['wordId'] = 'tampered_w1';
      tamperedPayload['entries'] = tamperedEntries;
      
      backupMap['payload_str'] = jsonEncode(tamperedPayload);

      final tamperedJson = jsonEncode(backupMap);

      expect(
        () => exportService.importBackup(tamperedJson),
        throwsA(isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('integrity check failed'),
        )),
      );
    });

    test('Handles invalid JSON format', () {
      expect(
        () => exportService.importBackup('invalid_json'),
        throwsA(isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('Not valid JSON'),
        )),
      );
    });

    test('Handles missing payload or checksum', () {
      expect(
        () => exportService.importBackup('{"invalid": "data"}'),
        throwsA(isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('Missing payload or checksum'),
        )),
      );
    });
  });
}
