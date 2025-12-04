import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../settings/presentation/pages/settings_page.dart';
import '../../domain/entities/visitor_entity.dart';
import '../providers/visitor_list_provider.dart';
import 'visitor_form_page.dart';

class VisitorListPage extends ConsumerStatefulWidget {
  const VisitorListPage({super.key});

  @override
  ConsumerState<VisitorListPage> createState() => _VisitorListPageState();
}

class _VisitorListPageState extends ConsumerState<VisitorListPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listState = ref.watch(visitorListProvider);
    final listNotifier = ref.read(visitorListProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buku Tamu Digital'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, size: 28),
            tooltip: 'Pengaturan',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and filter section
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Search field
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      labelText: 'Cari Pengunjung',
                      hintText: 'Nama, nomor HP, atau plat nomor',
                      prefixIcon: const Icon(Icons.search, size: 28),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                listNotifier.setSearchQuery('');
                              },
                            )
                          : null,
                    ),
                    style: const TextStyle(fontSize: 16),
                    onChanged: (query) {
                      listNotifier.setSearchQuery(query);
                    },
                  ),
                  const SizedBox(height: 16),

                  // Quick filter buttons
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _FilterChip(
                        label: 'Hari Ini',
                        onTap: () => listNotifier.setFilterToday(),
                      ),
                      _FilterChip(
                        label: 'Minggu Ini',
                        onTap: () => listNotifier.setFilterThisWeek(),
                      ),
                      _FilterChip(
                        label: 'Bulan Ini',
                        onTap: () => listNotifier.setFilterThisMonth(),
                      ),
                      if (listState.filter.hasFilters)
                        _FilterChip(
                          label: 'Hapus Filter',
                          icon: Icons.clear,
                          onTap: () {
                            _searchController.clear();
                            listNotifier.clearFilters();
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Visitor count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: ${listState.visitors.length} pengunjung',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (listState.isLoading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),

         // Visitor list
          Expanded(
            child: listState.errorMessage != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(
                          listState.errorMessage!,
                          style: const TextStyle(fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : listState.visitors.isEmpty && !listState.isLoading
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people_outline,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              listState.filter.hasFilters
                                  ? 'Tidak ada data ditemukan'
                                  : 'Belum ada data pengunjung',
                              style: const TextStyle(fontSize: 18),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => listNotifier.loadVisitors(),
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: listState.visitors.length,
                          itemBuilder: (context, index) {
                            final visitor = listState.visitors[index];
                            return _VisitorListItem(
                              visitor: visitor,
                              onTap: () {
                                // Navigate to detail page (to be implemented)
                                showDialog(
                                  context: context,
                                  builder: (_) => _VisitorDetailDialog(visitor: visitor),
                                );
                              },
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => const VisitorFormPage(),
            ),
          );
          if (result == true) {
            listNotifier.loadVisitors();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('TAMBAH', style: TextStyle(fontSize: 16)),
      ),
    );
  }
}

// Filter chip widget
class _FilterChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.primary),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16),
              const SizedBox(width: 4),
            ],
            Text(label, style: const TextStyle(fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

// Visitor list item widget
class _VisitorListItem extends StatelessWidget {
  final VisitorEntity visitor;
  final VoidCallback onTap;

  const _VisitorListItem({
    required this.visitor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Date/Time Column
              Container(
                width: 80,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Text(
                      DateFormat('dd').format(visitor.visitDateTime),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      DateFormat('MMM').format(visitor.visitDateTime),
                      style: const TextStyle(fontSize: 14),
                    ),
                    Text(
                      DateFormat('HH:mm').format(visitor.visitDateTime),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),

              // Visitor Info Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      visitor.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      visitor.phoneNumber,
                      style: const TextStyle(fontSize: 14),
                    ),
                    if (visitor.company != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        visitor.company!,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (visitor.plateNumber != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.directions_car,
                            size: 16,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            visitor.plateNumber!,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              // Arrow icon
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Simple visitor detail dialog
class _VisitorDetailDialog extends StatelessWidget {
  final VisitorEntity visitor;

  const _VisitorDetailDialog({required this.visitor});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Detail Pengunjung'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _DetailRow('Tanggal & Waktu', DateFormatter.formatDateTime(visitor.visitDateTime)),
            _DetailRow('Nama', visitor.name),
            _DetailRow('Nomor HP', visitor.phoneNumber),
            if (visitor.company != null) _DetailRow('Perusahaan', visitor.company!),
            if (visitor.meetingWith != null) _DetailRow('Bertemu', visitor.meetingWith!),
            if (visitor.purpose != null) _DetailRow('Keperluan', visitor.purpose!),
            if (visitor.plateNumber != null) _DetailRow('Plat Nomor', visitor.plateNumber!),
            if (visitor.idType != null) _DetailRow('Jenis ID', visitor.idType!),
            if (visitor.idNumber != null) _DetailRow('Nomor ID', visitor.idNumber!),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('TUTUP'),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
