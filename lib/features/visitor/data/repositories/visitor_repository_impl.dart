import '../../../../database/app_database.dart';
import '../../domain/entities/visitor_entity.dart';
import '../../domain/repositories/visitor_repository.dart';
import '../models/visitor_model.dart';

class VisitorRepositoryImpl implements VisitorRepository {
  final AppDatabase database;

  VisitorRepositoryImpl(this.database);

  @override
  Future<int> insertVisitor(VisitorEntity visitor) async {
    try {
      final model = VisitorModel.fromEntity(visitor);
      return await database.insertVisitor(model.toCompanion());
    } catch (e) {
      throw Exception('Failed to insert visitor: $e');
    }
  }

  @override
  Future<VisitorEntity?> getVisitorById(int id) async {
    try {
      final data = await database.getVisitorById(id);
      return data != null ? VisitorModel.fromData(data) : null;
    } catch (e) {
      throw Exception('Failed to get visitor: $e');
    }
  }

  @override
  Future<List<VisitorEntity>> getAllVisitors({
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final dataList = await database.getAllVisitors(
        limit: limit,
        offset: offset,
      );
      return dataList.map((data) => VisitorModel.fromData(data)).toList();
    } catch (e) {
      throw Exception('Failed to get all visitors: $e');
    }
  }

  @override
  Future<List<VisitorEntity>> getVisitorsByDateRange({
    required DateTime startDate,
    required DateTime endDate,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final dataList = await database.getVisitorsByDateRange(
        startDate: startDate,
        endDate: endDate,
        limit: limit,
        offset: offset,
      );
      return dataList.map((data) => VisitorModel.fromData(data)).toList();
    } catch (e) {
      throw Exception('Failed to filter visitors: $e');
    }
  }

  @override
  Future<List<VisitorEntity>> searchVisitors({
    required String query,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final dataList = await database.searchVisitors(
        query: query,
        limit: limit,
        offset: offset,
      );
      return dataList.map((data) => VisitorModel.fromData(data)).toList();
    } catch (e) {
      throw Exception('Failed to search visitors: $e');
    }
  }

  @override
  Future<VisitorEntity?> getRecentVisitorByPhone(String phoneNumber) async {
    try {
      final data = await database.getRecentVisitorByPhone(phoneNumber);
      return data != null ? VisitorModel.fromData(data) : null;
    } catch (e) {
      throw Exception('Failed to get recent visitor: $e');
    }
  }

  @override
  Future<VisitorEntity?> getRecentVisitorByName(String name) async {
    try {
      final data = await database.getRecentVisitorByName(name);
      return data != null ? VisitorModel.fromData(data) : null;
    } catch (e) {
      throw Exception('Failed to get recent visitor: $e');
    }
  }

  @override
  Future<bool> updateVisitor(VisitorEntity visitor) async {
    try {
      final model = VisitorModel.fromEntity(visitor);
      return await database.updateVisitor(model.toData());
    } catch (e) {
      throw Exception('Failed to update visitor: $e');
    }
  }

  @override
  Future<int> deleteVisitor(int id) async {
    try {
      return await database.deleteVisitor(id);
    } catch (e) {
      throw Exception('Failed to delete visitor: $e');
    }
  }

  @override
  Future<int> getTotalVisitorCount() async {
    try {
      return await database.getTotalVisitorCount();
    } catch (e) {
      throw Exception('Failed to get total count: $e');
    }
  }

  @override
  Future<int> getVisitorCountByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      return await database.getVisitorCountByDateRange(
        startDate: startDate,
        endDate: endDate,
      );
    } catch (e) {
      throw Exception('Failed to get count by date range: $e');
    }
  }
}
