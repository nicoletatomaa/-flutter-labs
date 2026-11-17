import 'package:equatable/equatable.dart';

import '../../data/models/fitness_data.dart';
import '../../data/models/workout_filter.dart';
import '../../data/models/workout_program.dart';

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
    this.data,
    this.errorMessage,
    this.query = '',
    this.filterId = WorkoutFilter.allId,
    this.sort = ProgramSort.recommended,
    this.favoriteIds = const {},
    this.favoritesOnly = false,
  });

  final HomeStatus status;
  final FitnessData? data;
  final String? errorMessage;

  final String query;
  final String filterId;
  final ProgramSort sort;
  final Set<String> favoriteIds;
  final bool favoritesOnly;

  bool isFavorite(String programId) => favoriteIds.contains(programId);

  bool get hasActiveFilters =>
      query.isNotEmpty || filterId != WorkoutFilter.allId || favoritesOnly;

  WorkoutProgram? programById(String id) {
    for (final p in data?.programs ?? const <WorkoutProgram>[]) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Lista afișată: căutare + filtru + favorite + sortare.
  List<WorkoutProgram> get visiblePrograms {
    final q = query.trim().toLowerCase();
    final result = (data?.programs ?? const <WorkoutProgram>[]).where((p) {
      if (filterId != WorkoutFilter.allId && p.category != filterId) {
        return false;
      }
      if (favoritesOnly && !favoriteIds.contains(p.id)) return false;
      if (q.isNotEmpty && !p.title.toLowerCase().contains(q)) return false;
      return true;
    }).toList();

    switch (sort) {
      case ProgramSort.recommended:
        break; // ordinea din JSON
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

  HomeState copyWith({
    HomeStatus? status,
    FitnessData? data,
    String? errorMessage,
    String? query,
    String? filterId,
    ProgramSort? sort,
    Set<String>? favoriteIds,
    bool? favoritesOnly,
  }) {
    return HomeState(
      status: status ?? this.status,
      data: data ?? this.data,
      // mesajul de eroare se păstrează doar cât timp suntem în starea error
      errorMessage: errorMessage ??
          ((status ?? this.status) == HomeStatus.error
              ? this.errorMessage
              : null),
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
        data,
        errorMessage,
        query,
        filterId,
        sort,
        favoriteIds,
        favoritesOnly,
      ];
}
