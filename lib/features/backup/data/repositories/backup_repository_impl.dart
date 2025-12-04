import 'package:path_provider/path_provider.dart';

import '../../domain/entities/backup_info.dart';
import '../../domain/repositories/backup_repository.dart';
import '../datasources/backup_local_datasource.dart';
import '../datasources/google_drive_datasource.dart';

class BackupRepositoryImpl implements BackupRepository {
  final GoogleDriveDataSource driveDataSource;
  final BackupLocalDataSource localDataSource;

  BackupRepositoryImpl({
    required this.driveDataSource,
    required this.localDataSource,
  });

  @override
  bool get isSignedIn => driveDataSource.isSignedIn;

  @override
  String? get userEmail => driveDataSource.userEmail;

  @override
  Future<bool> signIn() async {
    // Try silent sign-in first
    final silentSuccess = await driveDataSource.signInSilently();
    if (silentSuccess) return true;

    // Fall back to interactive sign-in
    return await driveDataSource.signIn();
  }

  @override
  Future<void> signOut() async {
    await driveDataSource.signOut();
  }

  @override
  Future<BackupInfo> createBackup() async {
    if (!isSignedIn) {
      throw Exception('Not signed in to Google Drive');
    }

    try {
      // 1. Create local backup file
      final backupFile = await localDataSource.createDatabaseBackup();

      // 2. Upload to Google Drive
      final driveFileInfo = await driveDataSource.uploadBackup(backupFile);

      // 3. Delete local backup file
      if (await backupFile.exists()) {
        await backupFile.delete();
      }

      // 4. Return backup info
      return driveFileInfo;
    } catch (e) {
      throw Exception('Failed to create backup: $e');
    }
  }

  @override
  Future<List<BackupInfo>> listBackups() async {
    if (!isSignedIn) {
      throw Exception('Not signed in to Google Drive');
    }

    try {
      return await driveDataSource.listBackups();
    } catch (e) {
      throw Exception('Failed to list backups: $e');
    }
  }

  @override
  Future<void> restoreFromBackup(String backupId) async {
    if (!isSignedIn) {
      throw Exception('Not signed in to Google Drive');
    }

    try {
      // 1. Get backup info
      final backups = await listBackups();
      final backup = backups.firstWhere(
        (b) => b.id == backupId,
        orElse: () => throw Exception('Backup not found'),
      );

      // 2. Download backup to temp directory
      final tempDir = await getTemporaryDirectory();
      final downloadPath = '${tempDir.path}/${backup.name}';

      final downloadedFile = await driveDataSource.downloadBackup(
        backupId,
        backup.name,
        downloadPath,
      );

      // 3. Restore database from downloaded file
      await localDataSource.restoreDatabase(downloadedFile);

      // 4. Delete downloaded file
      if (await downloadedFile.exists()) {
        await downloadedFile.delete();
      }
    } catch (e) {
      throw Exception('Failed to restore backup: $e');
    }
  }

  @override
  Future<void> deleteBackup(String backupId) async {
    if (!isSignedIn) {
      throw Exception('Not signed in to Google Drive');
    }

    try {
      await driveDataSource.deleteBackup(backupId);
    } catch (e) {
      throw Exception('Failed to delete backup: $e');
    }
  }

  @override
  Future<int> getDatabaseSize() async {
    return await localDataSource.getDatabaseSize();
  }
}
