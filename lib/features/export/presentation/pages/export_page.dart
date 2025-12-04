import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../visitor/presentation/providers/providers.dart';
import '../../data/export_service.dart';

// Export provider
final exportServiceProvider = Provider((ref) {
  final repository = ref.watch(visitorRepositoryProvider);
  return ExportService(repository);
});

class ExportPage extends ConsumerStatefulWidget {
  const ExportPage({super.key});

  @override
  ConsumerState<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends ConsumerState<ExportPage> {
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isExporting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Default to current month
    _setFilterThisMonth();
  }

  void _setFilterThisMonth() {
    final now = DateTime.now();
    setState(() {
      _startDate = DateFormatter.startOfMonth(now);
      _endDate = DateFormatter.endOfMonth(now);
    });
  }

  void _setFilterAllTime() {
    setState(() {
      _startDate = null;
      _endDate = null;
    });
  }

  Future<void> _exportCSV() async {
    setState(() {
      _isExporting = true;
      _errorMessage = null;
    });

    try {
      final exportService = ref.read(exportServiceProvider);
      
      final file = await exportService.exportToCSV(
        startDate: _startDate,
        endDate: _endDate,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export berhasil: ${file.path}'),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: 'BAGIKAN',
              textColor: Colors.white,
              onPressed: () {
                // Share file (will work on Android/iOS)
                // On Windows, just show the path
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('File tersimpan di: ${file.path}'),
                    duration: const Duration(seconds: 5),
                  ),
                );
              },
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Gagal export: $e';
      });
    } finally {
      setState(() {
        _isExporting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final exportService = ref.watch(exportServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Export Data'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Instructions card
            Card(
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
                          'Informasi Export',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Export data pengunjung ke file CSV yang bisa dibuka dengan Excel, Google Sheets, atau aplikasi spreadsheet lainnya.',
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Date range selection
            const Text(
              'Pilih Rentang Tanggal',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Quick filter buttons
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _QuickFilterChip(
                  label: 'Hari Ini',
                  onTap: () {
                    final now = DateTime.now();
                    setState(() {
                      _startDate = DateFormatter.startOfDay(now);
                      _endDate = DateFormatter.endOfDay(now);
                    });
                  },
                ),
                _QuickFilterChip(
                  label: 'Minggu Ini',
                  onTap: () {
                    final now = DateTime.now();
                    setState(() {
                      _startDate = DateFormatter.startOfWeek(now);
                      _endDate = DateFormatter.endOfWeek(now);
                    });
                  },
                ),
                _QuickFilterChip(
                  label: 'Bulan Ini',
                  onTap: _setFilterThisMonth,
                ),
                _QuickFilterChip(
                  label: 'Semua Data',
                  onTap: _setFilterAllTime,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Custom date range
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DateRangeRow(
                      label: 'Dari Tanggal',
                      date: _startDate,
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _startDate ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setState(() => _startDate = DateFormatter.startOfDay(picked));
                        }
                      },
                    ),
                    const Divider(),
                    _DateRangeRow(
                      label: 'Sampai Tanggal',
                      date: _endDate,
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _endDate ?? DateTime.now(),
                          firstDate: _startDate ?? DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setState(() => _endDate = DateFormatter.endOfDay(picked));
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Visitor count preview
            FutureBuilder<int>(
              future: exportService.getVisitorCount(
                startDate: _startDate,
                endDate: _endDate,
              ),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          const Icon(Icons.people, size: 32),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Total data yang akan di-export',
                                style: TextStyle(fontSize: 14),
                              ),
                              Text(
                                '${snapshot.data} pengunjung',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            const SizedBox(height: 24),

            // Error message
            if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),

            // Export button
            SizedBox(
              height: 70,
              child: ElevatedButton.icon(
                icon: _isExporting
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.file_download, size: 28),
                label: Text(_isExporting ? 'EXPORTING...' : 'EXPORT KE CSV'),
                onPressed: _isExporting ? null : _exportCSV,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickFilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickFilterChip({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.primary),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: const TextStyle(fontSize: 14)),
      ),
    );
  }
}

class _DateRangeRow extends StatelessWidget {
  final String label;
  final DateTime? date;
  final VoidCallback onTap;

  const _DateRangeRow({
    required this.label,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 16)),
            Row(
              children: [
                Text(
                  date != null
                      ? DateFormat('dd MMM yyyy').format(date!)
                      : 'Pilih tanggal',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: date != null ? Colors.black87 : Colors.grey,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.calendar_today, size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
