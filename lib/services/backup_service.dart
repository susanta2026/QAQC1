import 'dart:convert';
import 'dart:io';
import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../data/database/database_helper.dart';
import 'storage_service.dart';

class BackupService {
  static final BackupService instance = BackupService._();
  BackupService._();

  static const List<String> _tables = [
    'projects',
    'material_certificates',
    'material_items',
    'material_photos',
    'certificate_verifications',
    'ndt_inspections',
    'ndt_joints',
    'joint_photos',
    'inspection_reports',
    'inspector_profiles',
    'custom_checklists',
    'change_history',
  ];

  /// Exports complete database JSON + all project files into a single ZIP archive.
  Future<String> exportFullBackup({String? destinationPath}) async {
    final db = await DatabaseHelper.instance.database;
    final Map<String, dynamic> dump = {
      'app': 'Q-Inspect',
      'version': 1,
      'exported_at': DateTime.now().toIso8601String(),
      'tables': <String, List<Map<String, dynamic>>>{},
    };

    for (final table in _tables) {
      final rows = await db.query(table);
      (dump['tables'] as Map<String, List<Map<String, dynamic>>>)[table] = rows;
    }

    final rootDir = await StorageService.instance.getRootDir();
    final backupDir = Directory(p.join(rootDir.path, 'Backups'));
    if (!await backupDir.exists()) await backupDir.create(recursive: true);

    final outPath = destinationPath ??
        p.join(backupDir.path,
            'QInspect_Backup_${DateTime.now().millisecondsSinceEpoch}.zip');

    final encoder = ZipFileEncoder();
    encoder.create(outPath);

    final manifestBytes = utf8.encode(jsonEncode(dump));
    encoder.addArchiveFile(
        ArchiveFile('q_inspect_db.json', manifestBytes.length, manifestBytes));

    final projectsDir = Directory(p.join(rootDir.path, 'Projects'));
    if (await projectsDir.exists()) {
      for (final entity in projectsDir.listSync(recursive: true)) {
        if (entity is File) {
          final relPath = p.relative(entity.path, from: rootDir.path);
          await encoder.addFile(entity, relPath);
        }
      }
    }

    encoder.close();
    return outPath;
  }

  /// Restores database tables and project files from a Q-Inspect backup ZIP.
  Future<int> restoreFullBackup(String zipPath) async {
    final bytes = await File(zipPath).readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);

    final manifestFile = archive.findFile('q_inspect_db.json');
    if (manifestFile == null) {
      throw Exception('Invalid Q-Inspect backup archive: missing q_inspect_db.json');
    }

    final rootDir = await StorageService.instance.getRootDir();
    for (final file in archive.files) {
      if (file.isFile && file.name != 'q_inspect_db.json') {
        final outFile = File(p.join(rootDir.path, file.name));
        await outFile.parent.create(recursive: true);
        await outFile.writeAsBytes(file.content as List<int>);
      }
    }

    final dump =
        jsonDecode(utf8.decode(manifestFile.content as List<int>)) as Map<String, dynamic>;
    final tablesMap = dump['tables'] as Map<String, dynamic>;

    final db = await DatabaseHelper.instance.database;
    int restoredCount = 0;

    await db.transaction((txn) async {
      for (final table in _tables) {
        final rows = tablesMap[table] as List<dynamic>? ?? [];
        for (final row in rows) {
          await txn.insert(
            table,
            Map<String, dynamic>.from(row as Map),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
          restoredCount++;
        }
      }
    });

    return restoredCount;
  }
}
