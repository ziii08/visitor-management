import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/visitor_entity.dart';
import '../../domain/repositories/visitor_repository.dart';
import 'providers.dart';

// Filter state
class VisitorListFilter {
  final DateTime? startDate;
  final DateTime? endDate;
  final String searchQuery;

  const VisitorListFilter({
    this.startDate,
    this.endDate,
    this.searchQuery = '',
  });

  VisitorListFilter copyWith({
    DateTime? startDate,
    DateTime? endDate,
    String? searchQuery,
  }) {
    return VisitorListFilter(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  bool get hasFilters =>
      startDate != null || endDate != null || searchQuery.isNotEmpty;
}

// List state
class VisitorListState {
  final List<VisitorEntity> visitors;
  final bool isLoading;
  final String? errorMessage;
  final VisitorListFilter filter;

  const VisitorListState({
    this.visitors = const [],
    this.isLoading = false,
    this.errorMessage,
    this.filter = const VisitorListFilter(),
  });

  VisitorListState copyWith({
    List<VisitorEntity>? visitors,
    bool? isLoading,
    String? errorMessage,
    VisitorListFilter? filter,
  }) {
    return VisitorListState(
      visitors: visitors ?? this.visitors,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      filter: filter ?? this.filter,
    );
  }
}

// List notifier
class VisitorListNotifier extends StateNotifier<VisitorListState> {
  final VisitorRepository repository;

  VisitorListNotifier(this.repository) : super(const VisitorListState()) {
    loadVisitors();
  }

  Future<void> loadVisitors() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      List<VisitorEntity> visitors;

      if (state.filter.searchQuery.isNotEmpty) {
        // Search mode
        visitors = await repository.searchVisitors(
          query: state.filter.searchQuery,
          limit: 100,
        );
      } else if (state.filter.startDate != null && 
                 state.filter.endDate != null) {
        // Date range filter
        visitors = await repository.getVisitorsByDateRange(
          startDate: state.filter.startDate!,
          endDate: state.filter.endDate!,
          limit: 100,
        );
      } else {
        // All visitors (default)
        visitors = await repository.getAllVisitors(limit: 100);
      }

      state = state.copyWith(visitors: visitors, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Gagal memuat data: $e',
      );
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(
      filter: state.filter.copyWith(searchQuery: query),
    );
    loadVisitors();
  }

  void setDateRange(DateTime? start, DateTime? end) {
    state = state.copyWith(
      filter: state.filter.copyWith(startDate: start, endDate: end),
    );
    loadVisitors();
  }

  void setFilterToday() {
    final now = DateTime.now();
    setDateRange(
      DateFormatter.startOfDay(now),
      DateFormatter.endOfDay(now),
    );
  }

  void setFilterThisWeek() {
    final now = DateTime.now();
    setDateRange(
      DateFormatter.startOfWeek(now),
      DateFormatter.endOfWeek(now),
    );
  }

  void setFilterThisMonth() {
    final now = DateTime.now();
    setDateRange(
      DateFormatter.startOfMonth(now),
      DateFormatter.endOfMonth(now),
    );
  }

  void clearFilters() {
    state = state.copyWith(filter: const VisitorListFilter());
    loadVisitors();
  }

  Future<void> deleteVisitor(int id) async {
    try {
      await repository.deleteVisitor(id);
      await loadVisitors();
    } catch (e) {
      state = state.copyWith(errorMessage: 'Gagal menghapus data: $e');
    }
  }
}

// Provider
final visitorListProvider =
    StateNotifierProvider<VisitorListNotifier, VisitorListState>(
  (ref) {
    final repository = ref.watch(visitorRepositoryProvider);
    return VisitorListNotifier(repository);
  },
);

// Visitor detail provider (for detail page)
final visitorDetailProvider = FutureProvider.family<VisitorEntity?, int>(
  (ref, id) async {
    final repository = ref.watch(visitorRepositoryProvider);
    return repository.getVisitorById(id);
  },
);
