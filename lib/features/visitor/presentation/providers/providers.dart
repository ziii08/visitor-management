import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../database/app_database.dart';
import '../../data/repositories/visitor_repository_impl.dart';
import '../../domain/repositories/visitor_repository.dart';

// Database provider (singleton)
final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(() => database.close());
  return database;
});

// Visitor repository provider
final visitorRepositoryProvider = Provider<VisitorRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return VisitorRepositoryImpl(database);
});
