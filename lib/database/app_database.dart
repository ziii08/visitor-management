import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/visitors_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Visitors])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        
        // Create indexes for better query performance
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_visit_datetime ON visitors(visit_date_time DESC)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_name ON visitors(name COLLATE NOCASE)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_phone ON visitors(phone_number)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_plate ON visitors(plate_number COLLATE NOCASE)',
        );
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Future migrations will go here
      },
    );
  }

  // ========== CRUD Operations ==========

  /// Insert a new visitor record
  Future<int> insertVisitor(VisitorsCompanion visitor) async {
    return await into(visitors).insert(visitor);
  }

  /// Get a single visitor by ID
  Future<VisitorData?> getVisitorById(int id) async {
    return await (select(visitors)..where((v) => v.id.equals(id)))
        .getSingleOrNull();
  }

  /// Get all visitors with pagination
  Future<List<VisitorData>> getAllVisitors({
    int limit = 50,
    int offset = 0,
  }) async {
    return await (select(visitors)
          ..orderBy([
            (v) => OrderingTerm.desc(v.visitDateTime),
          ])
          ..limit(limit, offset: offset))
        .get();
  }

  /// Get visitors within a date range
  Future<List<VisitorData>> getVisitorsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
    int limit = 100,
    int offset = 0,
  }) async {
    return await (select(visitors)
          ..where((v) =>
              v.visitDateTime.isBiggerOrEqualValue(startDate) &
              v.visitDateTime.isSmallerOrEqualValue(endDate))
          ..orderBy([
            (v) => OrderingTerm.desc(v.visitDateTime),
          ])
          ..limit(limit, offset: offset))
        .get();
  }

  /// Search visitors by name, phone, or plate number
  Future<List<VisitorData>> searchVisitors({
    required String query,
    int limit = 50,
    int offset = 0,
  }) async {
    final searchPattern = '%${query.toLowerCase()}%';
    
    return await (select(visitors)
          ..where((v) =>
              v.name.lower().like(searchPattern) |
              v.phoneNumber.like(searchPattern) |
              v.plateNumber.lower().like(searchPattern))
          ..orderBy([
            (v) => OrderingTerm.desc(v.visitDateTime),
          ])
          ..limit(limit, offset: offset))
        .get();
  }

  /// Get the most recent visitor by phone number (for quick entry)
  Future<VisitorData?> getRecentVisitorByPhone(String phoneNumber) async {
    return await (select(visitors)
          ..where((v) => v.phoneNumber.equals(phoneNumber))
          ..orderBy([
            (v) => OrderingTerm.desc(v.visitDateTime),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  /// Get the most recent visitor by name (for quick entry)
  Future<VisitorData?> getRecentVisitorByName(String name) async {
    return await (select(visitors)
          ..where((v) => v.name.lower().equals(name.toLowerCase()))
          ..orderBy([
            (v) => OrderingTerm.desc(v.visitDateTime),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  /// Update visitor record
  Future<bool> updateVisitor(VisitorData visitor) async {
    return await update(visitors).replace(visitor);
  }

  /// Delete visitor record
  Future<int> deleteVisitor(int id) async {
    return await (delete(visitors)..where((v) => v.id.equals(id))).go();
  }

  /// Get total visitor count
  Future<int> getTotalVisitorCount() async {
    final countExp = visitors.id.count();
    final query = selectOnly(visitors)..addColumns([countExp]);
    final result = await query.getSingle();
    return result.read(countExp) ?? 0;
  }

  /// Get visitor count for a specific date range
  Future<int> getVisitorCountByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final countExp = visitors.id.count();
    final query = selectOnly(visitors)
      ..addColumns([countExp])
      ..where(
        visitors.visitDateTime.isBiggerOrEqualValue(startDate) &
            visitors.visitDateTime.isSmallerOrEqualValue(endDate),
      );
    final result = await query.getSingle();
    return result.read(countExp) ?? 0;
  }

  /// Get database file path (for backup)
  static Future<String> getDatabasePath() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    return p.join(dbFolder.path, 'visitors.db');
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'visitors.db'));
    
    return NativeDatabase.createInBackground(file);
  });
}
