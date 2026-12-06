import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

class BackupService {
  static Future<String?> createBackup() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final dbFile = File(p.join(appDir.path, 'aulynza_desk.sqlite'));
      
      if (!await dbFile.exists()) return null;

      final backupDir = Directory(p.join(appDir.path, 'Aulynza Docs', 'Backups'));
      if (!await backupDir.exists()) await backupDir.create(recursive: true);

      final dateStr = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final backupFile = File(p.join(backupDir.path, 'aulynza_backup_$dateStr.sqlite'));

      await dbFile.copy(backupFile.path);
      return backupFile.path;
    } catch (e) {
      return null;
    }
  }
}