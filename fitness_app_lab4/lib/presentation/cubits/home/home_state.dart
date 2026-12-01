import 'package:equatable/equatable.dart';

import '../../../domain/entities/home_feed.dart';
import '../../../domain/entities/workout_filter.dart';
import '../../../domain/entities/workout_program.dart';

/// Stările principale ale ecranului.
enum HomeStatus { initial, loading, success, empty, error }

/// Opțiunile de sortare pentru "Workout Programs".
enum ProgramSort {
  recommended('Recommended'),
  nameAsc('Name (A-Z)'),
  caloriesDesc('Calories (high-low)'),
  durationAsc('Duration (short-long)');

  const ProgramSort(this.label);
  final String label;
}

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.feed,
    this.errorMessage,
    this.isRefreshing = false,
    this.query = '',
    this.filterId = WorkoutFilter.allId,
    this.sort = ProgramSort.recommended,
    this.favoriteIds = const {},
    this.favoritesOnly = false,
  });

  final HomeStatus status;
  final HomeFeed? feed;

  /// În starea [HomeStatus.error] e eroarea afișată pe tot ecranul.
  /// În starea [HomeStatus.success] înseamnă că un refresh a eșuat
  /// (datele vechi rămân pe ecran și apare un SnackBar).
  final String? errorMessage;

  /// true cât timp rulează un pull-to-refresh.
  final bool isRefreshing;

  final String query;
  final String filterId;
  final ProgramSort sort;
  final Set<String> favoriteIds;
  final bool favoritesOnly;

  bool isFavorite(String programId) => favoriteIds.contains(programId);

  bool get hasActiveFilters =>
      query.isNotEmpty || filterId != WorkoutFilter.allId || favoritesOnly;

  WorkoutProgram? programById(String id) {
    for (final p in feed?.programs ?? const <WorkoutProgram>[]) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Lista afișată: căutare + filtru + favorite + sortare.
  List<WorkoutProgram> get visiblePrograms {
    final q = query.trim().toLowerCase();
    final result = (feed?.programs ?? const <WorkoutProgram>[]).where((p) {
      if (filterId != WorkoutFilter.allId && p.category != filterId) {
        return false;
      }
      if (favoritesOnly && !favoriteIds.contains(p.id)) return false;
      if (q.isNotEmpty && !p.title.toLowerCase().contains(q)) return false;
      return true;
    }).toList();

    switch (sort) {
      case ProgramSort.recommended:
        break; // ordinea primită de la API
      case ProgramSort.nameAsc:
        result.sort(
            (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      case ProgramSort.caloriesDesc:
        result.sort((a, b) => b.calories.compareTo(a.calories));
      case ProgramSort.durationAsc:
        result.sort((a, b) => a.durationMinutes.compareTo(b.durationMinutes));
    }
    return result;
  }

  /// [errorMessage] nu se păstrează automat: dacă nu e dat explicit,
  /// rămâne doar cât timp starea e tot `error`.
  HomeState copyWith({
    HomeStatus? status,
    HomeFeed? feed,
    String? errorMessage,
    bool? isRefreshing,
    String? query,
    String? filterId,
    ProgramSort? sort,
    Set<String>? favoriteIds,
    bool? favoritesOnly,
  }) {
    final newStatus = status ?? this.status;
    return HomeState(
      status: newStatus,
      feed: feed ?? this.feed,
      errorMessage: errorMessage ??
          (newStatus == HomeStatus.error ? this.errorMessage : null),
      isRefreshing: isRefreshing ?? this.isRefreshing,
      query: query ?? this.query,
      filterId: filterId ?? this.filterId,
      sort: sort ?? this.sort,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
    );
  }

  @override
  List<Object?> get props => [
        status,
        feed,
        errorMessage,
        isRefreshing,
        query,
        filterId,
        sort,
        favoriteIds,
        favoritesOnly,
      ];
}
