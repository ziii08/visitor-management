import '../entities/backup_info.dart';

abstract class BackupRepository {
  /// Check if signed in to Google Drive
  bool get isSignedIn;

  /// Get current user email
  String? get userEmail;

  /// Sign in to Google Drive
  Future<bool> signIn();

  /// Sign out from Google Drive
  Future<void> signOut();

  /// Create and upload backup to Google Drive
  Future<BackupInfo> createBackup();

  /// List all backups from Google Drive
  Future<List<BackupInfo>> listBackups();

  /// Restore from a specific backup
  Future<void> restoreFromBackup(String backupId);

  /// Delete a backup from Google Drive
  Future<void> deleteBackup(String backupId);

  /// Get local database size
  Future<int> getDatabaseSize();
}
