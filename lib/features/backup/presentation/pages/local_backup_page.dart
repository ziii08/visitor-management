import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/backup_provider.dart';

// Local backup provider
final localBackupProvider = StateNotifierProvider<LocalBackupNotifier, LocalBackupState>(
  (ref) => LocalBackupNotifier(ref),
);

class LocalBackupState {
  final List<FileSystemEntity> localBackups;
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;

  const LocalBackupState({
    this.localBackups = const [],
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
  });

  LocalBackupState copyWith({
    List<FileSystemEntity>? localBackups,
    bool? isLoading,
    String? errorMessage,
    String? successMessage,
  }) {
    return LocalBackupState(
      localBackups: localBackups ?? this.localBackups,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }
}

class LocalBackupNotifier extends StateNotifier<LocalBackupState> {
  final Ref ref;
  
  LocalBackupNotifier(this.ref) : super(const LocalBackupState());

  Future<void> loadLocalBackups() async {
    state = state.copyWith(isLoading: true);

    try {
      // Get Downloads or Documents directory
      final directory = await _getBackupDirectory();
      
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      // List all .db files
      final files = directory.listSync()
          .where((file) => file.path.endsWith('.db'))
          .toList();

      files.sort((a, b) {
        final aStat = a.statSync();
        final bStat = b.statSync();
        return bStat.modified.compareTo(aStat.modified);
      });

      state = state.copyWith(localBackups: files, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Gagal memuat backup lokal: $e',
      );
    }
  }

  Future<File> createLocalBackup() async {
    state = state.copyWith(isLoading: true);

    try {
      final backupLocalSource = ref.read(backupLocalDataSourceProvider);
      
      // Create backup in temp first
      final tempBackup = await backupLocalSource.createDatabaseBackup();
      
      // Move to permanent location (Downloads/VisitorBackup)
      final backupDir = await _getBackupDirectory();
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }

      final fileName = tempBackup.uri.pathSegments.last;
      final permanentPath = '${backupDir.path}/$fileName';
      final permanentFile = await tempBackup.copy(permanentPath);
      
      // Delete temp
      await tempBackup.delete();

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Backup berhasil: ${permanentFile.path}',
      );

      await loadLocalBackups();
      return permanentFile;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Gagal membuat backup: $e',
      );
      rethrow;
    }
  }

  Future<void> restoreFromLocalFile(String filePath) async {
    state = state.copyWith(isLoading: true);

    try {
      final backupLocalSource = ref.read(backupLocalDataSourceProvider);
      final backupFile = File(filePath);

      await backupLocalSource.restoreDatabase(backupFile);

      state = state.copyWith(
        isLoading: false,
        successMessage: 'Database berhasil di-restore!',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Gagal restore: $e',
      );
    }
  }

  Future<void> deleteLocalBackup(String filePath) async {
    try {
      final file = File(filePath);
      await file.delete();
      
      state = state.copyWith(successMessage: 'Backup dihapus');
      await loadLocalBackups();
    } catch (e) {
      state = state.copyWith(errorMessage: 'Gagal menghapus: $e');
    }
  }

  Future<Directory> _getBackupDirectory() async {
    // Try to get Downloads directory (Android)
    Directory? directory;
    
    if (Platform.isAndroid) {
      // On Android, use external storage Downloads
      directory = Directory('/storage/emulated/0/Download/VisitorBackup');
    } else {
      // On other platforms, use app documents
      final appDir = await getApplicationDocumentsDirectory();
      directory = Directory('${appDir.path}/VisitorBackup');
    }

    return directory;
  }

  void clearMessages() {
    state = state.copyWith(errorMessage: null, successMessage: null);
  }
}

class LocalBackupPage extends ConsumerStatefulWidget {
  const LocalBackupPage({super.key});

  @override
  ConsumerState<LocalBackupPage> createState() => _LocalBackupPageState();
}

class _LocalBackupPageState extends ConsumerState<LocalBackupPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(localBackupProvider.notifier).loadLocalBackups();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(localBackupProvider);
    final notifier = ref.read(localBackupProvider.notifier);

    // Show messages
    ref.listen<LocalBackupState>(localBackupProvider, (previous, next) {
      if (next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: Colors.red,
          ),
        );
        notifier.clearMessages();
      }
      if (next.successMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.successMessage!),
            backgroundColor: Colors.green,
          ),
        );
        notifier.clearMessages();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup Lokal'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Info card
          Card(
            margin: const EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: const Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue),
                      SizedBox(width: 12),
                      Text(
                        'Backup Lokal',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Backup disimpan di folder Download/VisitorBackup. '
                    'File .db bisa dibagikan via WhatsApp atau disimpan di cloud storage pribadi.',
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ),

          // Backup Now Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              height: 70,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save, size: 28),
                label: const Text('BUAT BACKUP BARU'),
                onPressed: state.isLoading
                    ? null
                    : () async {
                        try {
                          await notifier.createLocalBackup();
                        } catch (e) {
                          // Error handled in notifier
                        }
                      },
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Import from File Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              height: 60,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.file_upload, size: 24),
                label: const Text('RESTORE DARI FILE'),
                onPressed: state.isLoading
                    ? null
                    : () async {
                        final result = await FilePicker.platform.pickFiles(
                          type: FileType.custom,
                          allowedExtensions: ['db'],
                        );

                        if (result != null && result.files.single.path != null) {
                          final confirmed = await _showRestoreConfirmation(context);
                          if (confirmed == true) {
                            await notifier.restoreFromLocalFile(result.files.single.path!);
                          }
                        }
                      },
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Backup list header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Backup Tersimpan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (state.isLoading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () => notifier.loadLocalBackups(),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Backup list
          Expanded(
            child: state.localBackups.isEmpty
                ? const Center(
                    child: Text(
                      'Belum ada backup lokal',
                      style: TextStyle(fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: state.localBackups.length,
                    itemBuilder: (context, index) {
                      final file = state.localBackups[index];
                      final stat = file.statSync();
                      final sizeKB = (stat.size / 1024).toStringAsFixed(1);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: const Icon(Icons.inventory, size: 32),
                          title: Text(
                            file.uri.pathSegments.last,
                            style: const TextStyle(fontSize: 14),
                          ),
                          subtitle: Text(
                            '${DateFormat('dd MMM yyyy, HH:mm').format(stat.modified)} • $sizeKB KB',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'restore') {
                                final confirmed = await _showRestoreConfirmation(context);
                                if (confirmed == true) {
                                  await notifier.restoreFromLocalFile(file.path);
                                }
                              } else if (value == 'delete') {
                                final confirmed = await _showDeleteConfirmation(context);
                                if (confirmed == true) {
                                  await notifier.deleteLocalBackup(file.path);
                                }
                              } else if (value == 'share') {
                                // Share file functionality
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('File: ${file.path}\n\nBisa dibagikan via file manager'),
                                    duration: const Duration(seconds: 5),
                                  ),
                                );
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'restore',
                                child: Row(
                                  children: [
                                    Icon(Icons.restore),
                                    SizedBox(width: 8),
                                    Text('Restore'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'share',
                                child: Row(
                                  children: [
                                    Icon(Icons.share),
                                    SizedBox(width: 8),
                                    Text('Bagikan'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text('Hapus', style: TextStyle(color: Colors.red)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showRestoreConfirmation(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Konfirmasi Restore'),
        content: const Text(
          'Restore akan MENGGANTI SEMUA DATA saat ini!\n\n'
          'Pastikan data terbaru sudah di-backup.\n\n'
          'Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('RESTORE'),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showDeleteConfirmation(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Backup'),
        content: const Text('Hapus file backup ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('HAPUS'),
          ),
        ],
      ),
    );
  }
}
