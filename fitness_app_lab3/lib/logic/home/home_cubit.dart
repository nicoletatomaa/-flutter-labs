import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/workout_filter.dart';
import '../../data/repositories/fitness_repository.dart';
import 'home_state.dart';

export 'home_state.dart';

/// Gestionează starea ecranului Home și a paginilor de detalii:
/// încărcare date, căutare, filtrare, sortare și favorite.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(const HomeState());

  final FitnessRepository _repository;

  /// Încarcă asincron datele din JSON: Loading -> Success / Empty / Error.
  Future<void> load() async {
    emit(state.copyWith(status: HomeStatus.loading));
    try {
      final data = await _repository.loadFitnessData();
      emit(state.copyWith(
        status: data.programs.isEmpty ? HomeStatus.empty : HomeStatus.success,
        data: data,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HomeStatus.error,
        errorMessage: 'Could not load workouts.\n$e',
      ));
    }
  }

  void search(String query) => emit(state.copyWith(query: query));

  void selectFilter(String filterId) =>
      emit(state.copyWith(filterId: filterId));

  void changeSort(ProgramSort sort) => emit(state.copyWith(sort: sort));

  void toggleFavorite(String programId) {
    final favorites = Set<String>.of(state.favoriteIds);
    if (!favorites.remove(programId)) favorites.add(programId);
    emit(state.copyWith(favoriteIds: favorites));
  }

  void toggleFavoritesOnly() =>
      emit(state.copyWith(favoritesOnly: !state.favoritesOnly));

  /// Resetează căutarea, filtrul și "doar favorite".
  void clearFilters() => emit(state.copyWith(
        query: '',
        filterId: WorkoutFilter.allId,
        favoritesOnly: false,
      ));
}
