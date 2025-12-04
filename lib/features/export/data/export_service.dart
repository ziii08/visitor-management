import 'dart:io';

import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../../visitor/domain/repositories/visitor_repository.dart';

class ExportService {
  final VisitorRepository repository;

  ExportService(this.repository);

  /// Export to CSV
  Future<File> exportToCSV({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    // 1. Query visitors within date range
    final visitors = startDate != null && endDate != null
        ? await repository.getVisitorsByDateRange(
            startDate: startDate,
            endDate: endDate,
            limit: 10000,
          )
        : await repository.getAllVisitors(limit: 10000);

    // 2. Convert to CSV format
    List<List<dynamic>> rows = [
      [
        'Tanggal',
        'Waktu',
        'Nama',
        'Nomor HP',
        'Perusahaan',
        'Bertemu Dengan',
        'Keperluan',
        'Plat Nomor',
        'Jenis ID',
        'Nomor ID'
      ]
    ];

    for (var visitor in visitors) {
      rows.add([
        DateFormat('dd-MM-yyyy').format(visitor.visitDateTime),
        DateFormat('HH:mm').format(visitor.visitDateTime),
        visitor.name,
        visitor.phoneNumber,
        visitor.company ?? '',
        visitor.meetingWith ?? '',
        visitor.purpose ?? '',
        visitor.plateNumber ?? '',
        visitor.idType ?? '',
        visitor.idNumber ?? '',
      ]);
    }

    // 3. Generate CSV file
    final csv = const ListToCsvConverter().convert(rows);

    // 4. Save to Downloads/Documents folder
    final directory = await getApplicationDocumentsDirectory();
    final fileName =
        'visitors_export_${DateFormat('yyyy-MM-dd').format(DateTime.now())}.csv';
    final file = File('${directory.path}/$fileName');
    await file.writeAsString(csv);

    return file;
  }

  /// Get visitor count for date range
  Future<int> getVisitorCount({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (startDate != null && endDate != null) {
      return await repository.getVisitorCountByDateRange(
        startDate: startDate,
        endDate: endDate,
      );
    } else {
      return await repository.getTotalVisitorCount();
    }
  }
}
