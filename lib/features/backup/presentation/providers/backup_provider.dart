import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../visitor/presentation/providers/providers.dart';
import '../../data/datasources/backup_local_datasource.dart';
import '../../data/datasources/google_drive_datasource.dart';
import '../../data/repositories/backup_repository_impl.dart';
import '../../domain/entities/backup_info.dart';
import '../../domain/repositories/backup_repository.dart';

// Backup data sources
final googleDriveDataSourceProvider = Provider((ref) => GoogleDriveDataSource());

final backupLocalDataSourceProvider = Provider((ref) {
  final database = ref.watch(databaseProvider);
  return BackupLocalDataSource(database);
});

// Backup repository
final backupRepositoryProvider = Provider<BackupRepository>((ref) {
  final driveDataSource = ref.watch(googleDriveDataSourceProvider);
  final localDataSource = ref.watch(backupLocalDataSourceProvider);
  
  return BackupRepositoryImpl(
    driveDataSource: driveDataSource,
    localDataSource: localDataSource,
  );
});

// Backup state
class BackupState {
  final bool isSignedIn;
  final String? userEmail;
  final List<BackupInfo> backups;
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;
  final int databaseSize;

  const BackupState({
    this.isSignedIn = false,
    this.userEmail,
    this.backups = const [],
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
    this.databaseSize = 0,
  });

  BackupState copyWith({
    bool? isSignedIn,
    String? userEmail,
    List<BackupInfo>? backups,
    bool? isLoading,
    String? errorMessage,
    String? successMessage,
    int? databaseSize,
  }) {
    return BackupState(
      isSignedIn: isSignedIn ?? this.isSignedIn,
      userEmail: userEmail ?? this.userEmail,
      backups: backups ?? this.backups,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      successMessage: successMessage,
      databaseSize: databaseSize ?? this.databaseSize,
    );
  }
}

// Backup notifier
class BackupNotifier extends StateNotifier<BackupState> {
  final BackupRepository repository;

  BackupNotifier(this.repository) : super(const BackupState()) {
    _init();
  }

  Future<void> _init() async {
    // Load database size
    final size = await repository.getDatabaseSize();
    state = state.copyWith(databaseSize: size);

    // Try silent sign-in
    await signIn(silent: true);

    if (state.isSignedIn) {
      await loadBackups();
    }
  }

  Future<void> signIn({bool silent = false}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final success = await repository.signIn();
      
      if (success) {
        state = state.copyWith(
          isSignedIn: true,
          userEmail: repository.userEmail,
          isLoading: false,
        );
        await loadBackups();
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: silent ? null : 'Sign in dibatalkan',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Gagal sign in: $e',
      );
    }
  }

  Future<void> signOut() async {
    await repository.signOut();
    state = const BackupState();
  }

  Future<void> loadBackups() async {
    if (!state.isSignedIn) return;

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final backups = await repository.listBackups();
      state = state.copyWith(backups: backups, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Gagal memuat backup: $e',
      );
    }
  }

  Future<void> createBackup() async {
    if (!state.isSignedIn) {
      state = state.copyWith(errorMessage: 'Silakan sign in terlebih dahulu');
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      await repository.createBackup();
      
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Backup berhasil dibuat',
      );

      // Reload backups list
      await loadBackups();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Gagal membuat backup: $e',
      );
    }
  }

  Future<void> restoreBackup(String backupId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      await repository.restoreFromBackup(backupId);
      
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Database berhasil di-restore. Aplikasi akan restart.',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Gagal restore: $e',
      );
    }
  }

  Future<void> deleteBackup(String backupId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      await repository.deleteBackup(backupId);
      
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Backup berhasil dihapus',
      );

      await loadBackups();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Gagal menghapus backup: $e',
      );
    }
  }

  void clearMessages() {
    state = state.copyWith(errorMessage: null, successMessage: null);
  }
}

// Backup provider
final backupProvider = StateNotifierProvider<BackupNotifier, BackupState>(
  (ref) {
    final repository = ref.watch(backupRepositoryProvider);
    return BackupNotifier(repository);
  },
);
