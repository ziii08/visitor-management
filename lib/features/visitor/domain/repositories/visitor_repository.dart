import '../entities/visitor_entity.dart';

/// Abstract repository defining visitor data operations
abstract class VisitorRepository {
  /// Insert a new visitor record
  Future<int> insertVisitor(VisitorEntity visitor);

  /// Get a visitor by ID
  Future<VisitorEntity?> getVisitorById(int id);

  /// Get all visitors with pagination
  Future<List<VisitorEntity>> getAllVisitors({
    int limit = 50,
    int offset = 0,
  });

  /// Get visitors within a date range
  Future<List<VisitorEntity>> getVisitorsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
    int limit = 50,
    int offset = 0,
  });

  /// Search visitors by query (name, phone, plate)
  Future<List<VisitorEntity>> searchVisitors({
    required String query,
    int limit = 50,
    int offset = 0,
  });

  /// Get the most recent visitor by phone (for quick entry)
  Future<VisitorEntity?> getRecentVisitorByPhone(String phoneNumber);

  /// Get the most recent visitor by name (for quick entry)
  Future<VisitorEntity?> getRecentVisitorByName(String name);

  /// Update a visitor record
  Future<bool> updateVisitor(VisitorEntity visitor);

  /// Delete a visitor record
  Future<int> deleteVisitor(int id);

  /// Get total visitor count
  Future<int> getTotalVisitorCount();

  /// Get visitor count for a date range
  Future<int> getVisitorCountByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  });
}
