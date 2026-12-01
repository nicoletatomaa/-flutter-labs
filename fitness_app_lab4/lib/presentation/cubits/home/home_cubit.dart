import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/result/result.dart';
import '../../../domain/entities/workout_filter.dart';
import '../../../domain/usecases/get_home_feed.dart';
import 'home_state.dart';

export 'home_state.dart';

/// Gestionează starea ecranului Home: încărcarea datelor de la API,
/// pull-to-refresh, căutare, filtrare, sortare și favorite.
/// Nu știe nimic despre HTTP: vorbește doar cu use case-ul [GetHomeFeed].
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._getHomeFeed) : super(const HomeState());

  final GetHomeFeed _getHomeFeed;

  /// Prima încărcare (sau "Try again"): Loading -> Success / Empty / Error.
  Future<void> load() async {
    emit(state.copyWith(status: HomeStatus.loading));

    final result = await _getHomeFeed();
    if (isClosed) return;

    switch (result) {
      case Success(:final data):
        emit(state.copyWith(
          status: data.programs.isEmpty ? HomeStatus.empty : HomeStatus.success,
          feed: data,
        ));
      case Failed(:final failure):
        emit(state.copyWith(
          status: HomeStatus.error,
          errorMessage: failure.message,
        ));
    }
  }

  /// Pull-to-refresh: datele vechi rămân pe ecran cât timp se reîncarcă.
  /// Dacă cererea eșuează, păstrăm datele și setăm [HomeState.errorMessage]
  /// (UI-ul afișează un SnackBar).
  Future<void> refresh() async {
    if (state.feed == null) return load();
    if (state.isRefreshing) return;

    emit(state.copyWith(isRefreshing: true));
    final result = await _getHomeFeed();
    if (isClosed) return;

    switch (result) {
      case Success(:final data):
        emit(state.copyWith(
          status: data.programs.isEmpty ? HomeStatus.empty : HomeStatus.success,
          feed: data,
          isRefreshing: false,
        ));
      case Failed(:final failure):
        emit(state.copyWith(
          isRefreshing: false,
          errorMessage: failure.message,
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
