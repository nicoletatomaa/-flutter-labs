import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:fitness_app_lab3/data/models/fitness_data.dart';
import 'package:fitness_app_lab3/data/repositories/fitness_repository.dart';
import 'package:fitness_app_lab3/logic/home/home_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

/// Repository de test: returnează datele date sau aruncă o eroare.
class FakeRepository implements FitnessRepository {
  FakeRepository({this.data, this.error});

  final FitnessData? data;
  final Object? error;

  @override
  Future<FitnessData> loadFitnessData() async {
    if (error != null) throw error!;
    return data!;
  }
}

void main() {
  late Map<String, dynamic> json;
  late FitnessData data;

  setUpAll(() {
    json = jsonDecode(File('assets/data/fitness_data.json').readAsStringSync())
        as Map<String, dynamic>;
    data = FitnessData.fromJson(json);
  });

  group('FitnessData.fromJson', () {
    test('parsează tot fișierul JSON', () {
      expect(data.header.greeting, 'Good Morning');
      expect(data.challenge.completed, 15);
      expect(data.featuredPlans, hasLength(2));
      expect(data.filters.map((f) => f.id),
          ['all', 'pilates', 'cardio', 'boxing', 'yoga']);
      expect(data.programs, hasLength(3));
      expect(data.gym.formattedPrice, '\$69.00');
      expect(data.gym.amenities, hasLength(2));
    });

    test('deduce categoria programelor din titlu', () {
      expect(data.programs.map((p) => p.category),
          ['yoga', 'strength', 'cardio']);
    });
  });

  group('HomeCubit', () {
    blocTest<HomeCubit, HomeState>(
      'Loading -> Success',
      build: () => HomeCubit(FakeRepository(data: data)),
      act: (c) => c.load(),
      expect: () => [
        const HomeState(status: HomeStatus.loading),
        HomeState(status: HomeStatus.success, data: data),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'Loading -> Empty când nu există programe',
      build: () {
        final copy = jsonDecode(jsonEncode(json)) as Map<String, dynamic>;
        ((copy['fitnessHomePage'] as Map)['workoutPrograms'] as Map)['items'] =
            [];
        return HomeCubit(FakeRepository(data: FitnessData.fromJson(copy)));
      },
      act: (c) => c.load(),
      skip: 1,
      verify: (c) => expect(c.state.status, HomeStatus.empty),
    );

    blocTest<HomeCubit, HomeState>(
      'Loading -> Error când încărcarea eșuează',
      build: () => HomeCubit(FakeRepository(error: Exception('boom'))),
      act: (c) => c.load(),
      skip: 1,
      verify: (c) {
        expect(c.state.status, HomeStatus.error);
        expect(c.state.errorMessage, contains('boom'));
      },
    );

    blocTest<HomeCubit, HomeState>(
      'căutare',
      build: () => HomeCubit(FakeRepository(data: data)),
      act: (c) async {
        await c.load();
        c.search('ARM');
      },
      verify: (c) => expect(
          c.state.visiblePrograms.map((p) => p.id), ['wp002']),
    );

    blocTest<HomeCubit, HomeState>(
      'filtrare pe categorie',
      build: () => HomeCubit(FakeRepository(data: data)),
      act: (c) async {
        await c.load();
        c.selectFilter('cardio');
      },
      verify: (c) =>
          expect(c.state.visiblePrograms.map((p) => p.id), ['wp003']),
    );

    blocTest<HomeCubit, HomeState>(
      'filtru fără rezultate (Pilates) => listă goală',
      build: () => HomeCubit(FakeRepository(data: data)),
      act: (c) async {
        await c.load();
        c.selectFilter('pilates');
      },
      verify: (c) => expect(c.state.visiblePrograms, isEmpty),
    );

    for (final (sort, expected) in [
      (ProgramSort.recommended, ['wp001', 'wp002', 'wp003']),
      (ProgramSort.nameAsc, ['wp002', 'wp003', 'wp001']),
      (ProgramSort.caloriesDesc, ['wp003', 'wp001', 'wp002']),
      (ProgramSort.durationAsc, ['wp003', 'wp001', 'wp002']),
    ]) {
      blocTest<HomeCubit, HomeState>(
        'sortare ${sort.name}',
        build: () => HomeCubit(FakeRepository(data: data)),
        act: (c) async {
          await c.load();
          c.changeSort(sort);
        },
        verify: (c) =>
            expect(c.state.visiblePrograms.map((p) => p.id), expected),
      );
    }

    blocTest<HomeCubit, HomeState>(
      'adăugare / eliminare din favorite + doar favorite',
      build: () => HomeCubit(FakeRepository(data: data)),
      act: (c) async {
        await c.load();
        c.toggleFavorite('wp001');
        c.toggleFavorite('wp003');
        c.toggleFavorite('wp003');
        c.toggleFavoritesOnly();
      },
      verify: (c) {
        expect(c.state.favoriteIds, {'wp001'});
        expect(c.state.visiblePrograms.map((p) => p.id), ['wp001']);
      },
    );

    blocTest<HomeCubit, HomeState>(
      'clearFilters resetează căutarea și filtrele, dar păstrează favoritele',
      build: () => HomeCubit(FakeRepository(data: data)),
      act: (c) async {
        await c.load();
        c.toggleFavorite('wp001');
        c.search('xyz');
        c.selectFilter('yoga');
        c.toggleFavoritesOnly();
        c.clearFilters();
      },
      verify: (c) {
        expect(c.state.hasActiveFilters, isFalse);
        expect(c.state.visiblePrograms, hasLength(3));
        expect(c.state.favoriteIds, {'wp001'});
      },
    );
  });
}
