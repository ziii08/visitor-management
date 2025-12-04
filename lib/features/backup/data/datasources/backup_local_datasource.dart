import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../database/app_database.dart';

class BackupLocalDataSource {
  final AppDatabase database;

  BackupLocalDataSource(this.database);

  /// Create a backup copy of the database
  Future<File> createDatabaseBackup() async {
    try {
      // 1. Get database file path
      final dbPath = await AppDatabase.getDatabasePath();
      final dbFile = File(dbPath);

      if (!await dbFile.exists()) {
        throw Exception('Database file not found at $dbPath');
      }

      // 2. Create backup filename with timestamp
      final timestamp = DateFormat('yyyy-MM-dd-HH-mm').format(DateTime.now());
      final backupName = 'backup-$timestamp.db';

      // 3. Copy to temp directory
      final tempDir = await getTemporaryDirectory();
      final backupPath = '${tempDir.path}/$backupName';
      final backupFile = await dbFile.copy(backupPath);

      print('Backup created: $backupPath (${await backupFile.length()} bytes)');
      return backupFile;
    } catch (e) {
      throw Exception('Failed to create backup: $e');
    }
  }

  /// Restore database from backup file
  Future<void> restoreDatabase(File backupFile) async {
    try {
      // 1. Validate backup file exists
      if (!await backupFile.exists()) {
        throw Exception('Backup file not found');
      }

      // 2. Validate it's a valid SQLite file
      if (!await _isValidSQLiteFile(backupFile)) {
        throw Exception('Invalid SQLite database file');
      }

      // 3. Get current database path
      final dbPath = await AppDatabase.getDatabasePath();
      final currentDb = File(dbPath);

      // 4. Create safety backup of current database
      final safetyBackupPath = '$dbPath.safety';
      final safetyBackup = File(safetyBackupPath);
      
      if (await currentDb.exists()) {
        await currentDb.copy(safetyBackupPath);
        print('Safety backup created at $safetyBackupPath');
      }

      try {
        // 5. Replace current database with backup
        await backupFile.copy(dbPath);
        print('Database replaced with backup');

        // 6. Delete safety backup on success
        if (await safetyBackup.exists()) {
          await safetyBackup.delete();
        }
      } catch (e) {
        // Rollback: Restore from safety backup
        print('Restore failed, rolling back...');
        
        if (await safetyBackup.exists()) {
          await safetyBackup.copy(dbPath);
          print('Rolled back to previous database');
        }
        
        rethrow;
      }
    } catch (e) {
      throw Exception('Failed to restore database: $e');
    }
  }

  /// Validate if file is a valid SQLite database
  Future<bool> _isValidSQLiteFile(File file) async {
    try {
      final bytes = await file.openRead(0, 16).first;
      
      // SQLite files start with "SQLite format 3\0"
      const sqliteHeader = [
        0x53, 0x51, 0x4c, 0x69, 0x74, 0x65, 0x20,
        0x66, 0x6f, 0x72, 0x6d, 0x61, 0x74, 0x20, 0x33, 0x00
      ];

      if (bytes.length < 16) return false;

      for (int i = 0; i < 16; i++) {
        if (bytes[i] != sqliteHeader[i]) {
          return false;
        }
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get database file size
  Future<int> getDatabaseSize() async {
    try {
      final dbPath = await AppDatabase.getDatabasePath();
      final dbFile = File(dbPath);
      if (await dbFile.exists()) {
        return await dbFile.length();
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }
}
