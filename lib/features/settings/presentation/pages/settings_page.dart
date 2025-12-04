import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/pin_provider.dart';
import '../../../backup/presentation/pages/backup_settings_page.dart';
import '../../../backup/presentation/pages/local_backup_page.dart';
import '../../../export/presentation/pages/export_page.dart';
import 'pin_entry_page.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to avoid context issues in initState
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuthentication();
    });
  }

  Future<void> _checkAuthentication() async {
    final pinState = ref.read(pinProvider);

    if (pinState.isPinSet && !pinState.isAuthenticated) {
      // PIN sudah diset tapi belum authenticated, minta PIN
      final authenticated = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => const PinEntryPage(
            title: 'Masukkan PIN',
            subtitle: 'PIN diperlukan untuk mengakses pengaturan',
            isSetup: false,
          ),
        ),
      );

      if (authenticated != true && mounted) {
        // User cancel atau PIN salah, kembali
        Navigator.pop(context);
      }
    }
    // Jika PIN belum diset, user bisa akses settings tanpa PIN
    // dan bisa setup PIN dari menu "Ganti PIN"
  }

  Future<bool?> _showPinSetupDialog() {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Lindungi Pengaturan'),
        content: const Text(
          'Anda belum membuat PIN.\n\n'
          'PIN akan melindungi akses ke pengaturan, backup, dan export data.\n\n'
          'Buat PIN sekarang?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('NANTI'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('BUAT PIN'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pinState = ref.watch(pinProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        centerTitle: true,
        actions: [
          if (pinState.isAuthenticated)
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Keluar dari Pengaturan',
              onPressed: () {
                ref.read(pinProvider.notifier).logout();
                Navigator.pop(context);
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Security Section
          const _SectionHeader(title: 'Keamanan'),
          _SettingsTile(
            icon: pinState.isPinSet ? Icons.pin : Icons.pin_outlined,
            title: pinState.isPinSet ? 'Ganti PIN' : 'Buat PIN',
            subtitle: pinState.isPinSet ? 'PIN sudah diatur' : 'Lindungi pengaturan dengan PIN',
            onTap: () {
              if (pinState.isPinSet) {
                _navigateToChangePin();
              } else {
                _navigateToSetupPin();
              }
            },
          ),
          if (pinState.isPinSet)
            _SettingsTile(
              icon: Icons.lock_reset,
              title: 'Reset PIN',
              subtitle: 'Hapus PIN proteksi',
              trailing: const Icon(Icons.warning, color: Colors.orange),
              onTap: () => _confirmResetPin(),
            ),
          const Divider(height: 32),

          // Backup Section
          const _SectionHeader(title: 'Backup & Restore'),
          _SettingsTile(
            icon: Icons.save_alt,
            title: 'Backup Lokal',
            subtitle: 'Simpan database ke perangkat',
            onTap: () => _navigateTo(const LocalBackupPage()),
          ),
          _SettingsTile(
            icon: Icons.cloud_upload,
            title: 'Backup ke Google Drive',
            subtitle: 'Backup online (perlu Google account)',
            onTap: () => _navigateTo(const BackupSettingsPage()),
          ),
          const Divider(height: 32),

          // Export Section
          const _SectionHeader(title: 'Export Data'),
          _SettingsTile(
            icon: Icons.file_download,
            title: 'Export ke CSV',
            subtitle: 'Export data untuk Excel/Sheets',
            onTap: () => _navigateTo(const ExportPage()),
          ),
          const Divider(height: 32),

          // App Info
          const _SectionHeader(title: 'Informasi Aplikasi'),
          const _SettingsTile(
            icon: Icons.info_outline,
            title: 'Versi Aplikasi',
            subtitle: '1.0.0',
            trailing: SizedBox.shrink(),
          ),
          const _SettingsTile(
            icon: Icons.business,
            title: 'Buku Tamu Digital',
            subtitle: 'Visitor Management System',
            trailing: SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  void _navigateTo(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  Future<void> _navigateToSetupPin() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const PinEntryPage(
          title: 'Buat PIN',
          subtitle: 'PIN akan melindungi akses pengaturan',
          isSetup: true,
        ),
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PIN berhasil dibuat!'),
          backgroundColor: Colors.green,
        ),
      );
      // Refresh PIN state
      ref.read(pinProvider.notifier).refresh();
    }
  }

  Future<void> _navigateToChangePin() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const _ChangePinDialog(),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PIN berhasil diubah'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _confirmResetPin() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Reset PIN'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus PIN?\n\n'
          'Pengaturan tidak akan terlindungi lagi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('RESET PIN'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(pinProvider.notifier).resetPin();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PIN berhasil di-reset'),
            backgroundColor: Colors.orange,
          ),
        );
        Navigator.pop(context);
      }
    }
  }
}

// Section Header Widget
class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

// Settings Tile Widget
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 32),
        title: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        subtitle: Text(subtitle),
        trailing: trailing ?? const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

// Change PIN Dialog
class _ChangePinDialog extends ConsumerStatefulWidget {
  const _ChangePinDialog();

  @override
  ConsumerState<_ChangePinDialog> createState() => _ChangePinDialogState();
}

class _ChangePinDialogState extends ConsumerState<_ChangePinDialog> {
  final _oldPinController = TextEditingController();
  final _newPinController = TextEditingController();
  final _confirmPinController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _oldPinController.dispose();
    _newPinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    setState(() => _errorMessage = null);

    final oldPin = _oldPinController.text;
    final newPin = _newPinController.text;
    final confirmPin = _confirmPinController.text;

    // Validate
    final pinService = ref.read(pinServiceProvider);
    
    if (!pinService.isValidPinFormat(newPin)) {
      setState(() => _errorMessage = 'PIN baru harus 4-6 digit angka');
      return;
    }

    if (newPin != confirmPin) {
      setState(() => _errorMessage = 'PIN baru tidak cocok');
      return;
    }

    // Change PIN
    final success = await ref.read(pinProvider.notifier).changePin(oldPin, newPin);

    if (success && mounted) {
      Navigator.pop(context, true);
    } else {
      setState(() => _errorMessage = 'PIN lama salah');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ganti PIN'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _oldPinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'PIN Lama',
                counterText: '',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _newPinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'PIN Baru',
                counterText: '',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _confirmPinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Konfirmasi PIN Baru',
                counterText: '',
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('BATAL'),
        ),
        ElevatedButton(
          onPressed: _handleSubmit,
          child: const Text('SIMPAN'),
        ),
      ],
    );
  }
}
