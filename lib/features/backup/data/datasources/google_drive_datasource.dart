import 'dart:io';

import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;

import '../../domain/entities/backup_info.dart';

class GoogleDriveDataSource {
  static const String _backupFolderName = 'VisitorBackup';
  
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [drive.DriveApi.driveFileScope],
  );

  GoogleSignInAccount? _currentUser;
  drive.DriveApi? _driveApi;

  /// Check if user is signed in
  bool get isSignedIn => _currentUser != null;

  /// Get current user email
  String? get userEmail => _currentUser?.email;

  /// Sign in with Google
  Future<bool> signIn() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) {
        return false; // User cancelled
      }

      _currentUser = account;
      
      // Initialize Drive API with authenticated client
      final authClient = await _googleSignIn.authenticatedClient();
      if (authClient == null) {
        throw Exception('Failed to get authenticated client');
      }
      
      _driveApi = drive.DriveApi(authClient);
      return true;
    } catch (e) {
      print('Sign in error: $e');
      return false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    _currentUser = null;
    _driveApi = null;
  }

  /// Try to sign in silently (using cached credentials)
  Future<bool> signInSilently() async {
    try {
      final account = await _googleSignIn.signInSilently();
      if (account == null) {
        return false;
      }

      _currentUser = account;
      final authClient = await _googleSignIn.authenticatedClient();
      if (authClient == null) {
        return false;
      }
      
      _driveApi = drive.DriveApi(authClient);
      return true;
    } catch (e) {
      print('Silent sign in error: $e');
      return false;
    }
  }

  /// Get or create backup folder in Google Drive
  Future<String> _getOrCreateBackupFolder() async {
    if (_driveApi == null) {
      throw Exception('Not signed in to Google Drive');
    }

    // Search for existing folder
    final query = "name='$_backupFolderName' and "
        "mimeType='application/vnd.google-apps.folder' and "
        "trashed=false";

    final fileList = await _driveApi!.files.list(
      q: query,
      spaces: 'drive',
      $fields: 'files(id, name)',
    );

    if (fileList.files != null && fileList.files!.isNotEmpty) {
      // Folder exists
      return fileList.files!.first.id!;
    }

    // Create new folder
    final folder = drive.File()
      ..name = _backupFolderName
      ..mimeType = 'application/vnd.google-apps.folder';

    final createdFolder = await _driveApi!.files.create(folder);
    return createdFolder.id!;
  }

  /// Upload backup file to Google Drive
  Future<BackupInfo> uploadBackup(File backupFile) async {
    if (_driveApi == null) {
      throw Exception('Not signed in to Google Drive');
    }

    try {
      // Get backup folder ID
      final folderId = await _getOrCreateBackupFolder();

      // Prepare file metadata
      final fileName = backupFile.uri.pathSegments.last;
      final driveFile = drive.File()
        ..name = fileName
        ..parents = [folderId];

      // Read file as stream
      final media = drive.Media(
        backupFile.openRead(),
        await backupFile.length(),
      );

      // Upload to Drive
      final uploadedFile = await _driveApi!.files.create(
        driveFile,
        uploadMedia: media,
        $fields: 'id, name, size, createdTime',
      );

      return BackupInfo(
        id: uploadedFile.id!,
        name: uploadedFile.name!,
        sizeBytes: int.parse(uploadedFile.size ?? '0'),
        createdAt: uploadedFile.createdTime ?? DateTime.now(),
      );
    } catch (e) {
      throw Exception('Failed to upload backup: $e');
    }
  }

  /// List all backup files from Google Drive
  Future<List<BackupInfo>> listBackups() async {
    if (_driveApi == null) {
      throw Exception('Not signed in to Google Drive');
    }

    try {
      final folderId = await _getOrCreateBackupFolder();

      // Query for all .db files in backup folder
      final query = "'$folderId' in parents and "
          "name contains '.db' and "
          "trashed=false";

      final fileList = await _driveApi!.files.list(
        q: query,
        spaces: 'drive',
        orderBy: 'createdTime desc',
        $fields: 'files(id, name, size, createdTime)',
      );

      if (fileList.files == null || fileList.files!.isEmpty) {
        return [];
      }

      return fileList.files!.map((file) {
        return BackupInfo(
          id: file.id!,
          name: file.name!,
          sizeBytes: int.parse(file.size ?? '0'),
          createdAt: file.createdTime ?? DateTime.now(),
        );
      }).toList();
    } catch (e) {
      throw Exception('Failed to list backups: $e');
    }
  }

  /// Download backup file from Google Drive
  Future<File> downloadBackup(
    String fileId,
    String fileName,
    String savePath,
  ) async {
    if (_driveApi == null) {
      throw Exception('Not signed in to Google Drive');
    }

    try {
      // Download file
      final drive.Media? media = await _driveApi!.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as drive.Media?;

      if (media == null) {
        throw Exception('Failed to download file');
      }

      // Save to local file
      final file = File(savePath);
      final sink = file.openWrite();

      await media.stream.pipe(sink);
      await sink.close();

      return file;
    } catch (e) {
      throw Exception('Failed to download backup: $e');
    }
  }

  /// Delete backup file from Google Drive
  Future<void> deleteBackup(String fileId) async {
    if (_driveApi == null) {
      throw Exception('Not signed in to Google Drive');
    }

    try {
      await _driveApi!.files.delete(fileId);
    } catch (e) {
      throw Exception('Failed to delete backup: $e');
    }
  }
}
