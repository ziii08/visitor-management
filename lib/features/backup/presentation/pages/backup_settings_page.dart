import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/backup_provider.dart';
import '../../domain/entities/backup_info.dart';

class BackupSettingsPage extends ConsumerWidget {
  const BackupSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backupState = ref.watch(backupProvider);
    final backupNotifier = ref.read(backupProvider.notifier);

    // Show messages
    ref.listen<BackupState>(backupProvider, (previous, next) {
      if (next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: Colors.red,
          ),
        );
        backupNotifier.clearMessages();
      }
      if (next.successMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.successMessage!),
            backgroundColor: Colors.green,
          ),
        );
        backupNotifier.clearMessages();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup & Restore'),
        centerTitle: true,
      ),
      body: backupState.isLoading && backupState.backups.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Google Account Section
                  _GoogleAccountSection(
                    isSignedIn: backupState.isSignedIn,
                    userEmail: backupState.userEmail,
                    onSignIn: () => backupNotifier.signIn(),
                    onSignOut: () => backupNotifier.signOut(),
                  ),
                  const SizedBox(height: 24),

                  // Database Info
                  _DatabaseInfoCard(sizeBytes: backupState.databaseSize),
                  const SizedBox(height: 24),

                  // Backup Now Button
                  if (backupState.isSignedIn) ...[
                    SizedBox(
                      height: 70,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.backup, size: 28),
                        label: const Text('BACKUP SEKARANG'),
                        onPressed: backupState.isLoading
                            ? null
                            : () async {
                                final confirmed = await _showBackupConfirmation(context);
                                if (confirmed == true) {
                                  await backupNotifier.createBackup();
                                }
                              },
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Backup List
                    _BackupListSection(
                      backups: backupState.backups,
                      isLoading: backupState.isLoading,
                      onRestore: (backupId) async {
                        final confirmed = await _showRestoreConfirmation(context);
                        if (confirmed == true) {
                          await backupNotifier.restoreBackup(backupId);
                        }
                      },
                      onDelete: (backupId) async {
                        final confirmed = await _showDeleteConfirmation(context);
                        if (confirmed == true) {
                          await backupNotifier.deleteBackup(backupId);
                        }
                      },
                      onRefresh: () => backupNotifier.loadBackups(),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Future<bool?> _showBackupConfirmation(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Backup'),
        content: const Text('Backup database ke Google Drive?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('BACKUP'),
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
          'Restore akan MENGGANTI SEMUA DATA saat ini dengan data dari backup!\n\n'
          'Pastikan Anda sudah membuat backup data terbaru sebelum restore.\n\n'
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
        content: const Text('Hapus file backup ini dari Google Drive?'),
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

// Google Account Section Widget
class _GoogleAccountSection extends StatelessWidget {
  final bool isSignedIn;
  final String? userEmail;
  final VoidCallback onSignIn;
  final VoidCallback onSignOut;

  const _GoogleAccountSection({
    required this.isSignedIn,
    required this.userEmail,
    required this.onSignIn,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isSignedIn ? Icons.cloud_done : Icons.cloud_off,
                  size: 32,
                  color: isSignedIn ? Colors.green : Colors.grey,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isSignedIn ? 'Terhubung' : 'Tidak terhubung',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (userEmail != null)
                        Text(
                          userEmail!,
                          style: const TextStyle(fontSize: 14),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: isSignedIn
                  ? OutlinedButton.icon(
                      icon: const Icon(Icons.logout),
                      label: const Text('Sign Out'),
                      onPressed: onSignOut,
                    )
                  : ElevatedButton.icon(
                      icon: const Icon(Icons.login),
                      label: const Text('Sign In dengan Google'),
                      onPressed: onSignIn,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// Database Info Card
class _DatabaseInfoCard extends StatelessWidget {
  final int sizeBytes;

  const _DatabaseInfoCard({required this.sizeBytes});

  String get sizeFormatted {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const Icon(Icons.storage, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ukuran Database',
                    style: TextStyle(fontSize: 14),
                  ),
                  Text(
                    sizeFormatted,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Backup List Section
class _BackupListSection extends StatelessWidget {
  final List<BackupInfo> backups;
  final bool isLoading;
  final Function(String) onRestore;
  final Function(String) onDelete;
  final VoidCallback onRefresh;

  const _BackupListSection({
    required this.backups,
    required this.isLoading,
    required this.onRestore,
    required this.onDelete,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Riwayat Backup',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: isLoading ? null : onRefresh,
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        if (backups.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Text(
                  'Belum ada backup',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          )
        else
          ...backups.map((backup) => _BackupListItem(
            backup: backup,
            onRestore: () => onRestore(backup.id),
            onDelete: () => onDelete(backup.id),
          )),
      ],
    );
  }
}

// Backup List Item
class _BackupListItem extends StatelessWidget {
  final BackupInfo backup;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  const _BackupListItem({
    required this.backup,
    required this.onRestore,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.backup, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('dd MMM yyyy, HH:mm').format(backup.createdAt),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        backup.sizeFormatted,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.restore),
                    label: const Text('Restore'),
                    onPressed: onRestore,
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: onDelete,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                  ),
                  child: const Icon(Icons.delete),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
