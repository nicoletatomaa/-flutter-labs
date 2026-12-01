import 'package:bloc_test/bloc_test.dart';
import 'package:fitness_app_lab4/core/error/failures.dart';
import 'package:fitness_app_lab4/core/result/result.dart';
import 'package:fitness_app_lab4/domain/entities/home_feed.dart';
import 'package:fitness_app_lab4/domain/usecases/get_gym_details.dart';
import 'package:fitness_app_lab4/domain/usecases/get_home_feed.dart';
import 'package:fitness_app_lab4/presentation/cubits/gym/gym_cubit.dart';
import 'package:fitness_app_lab4/presentation/cubits/home/home_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  late HomeFeed feed;
  late FakeFitnessRepository repo;

  setUp(() {
    feed = feedEntity();
    repo = FakeFitnessRepository(
      feed: Success(feed),
      gym: Success(gymEntity()),
    );
  });

  HomeCubit homeCubit() => HomeCubit(GetHomeFeed(repo));

  group('HomeCubit', () {
    blocTest<HomeCubit, HomeState>(
      'Loading -> Success',
      build: homeCubit,
      act: (c) => c.load(),
      expect: () => [
        const HomeState(status: HomeStatus.loading),
        HomeState(status: HomeStatus.success, feed: feed),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'Loading -> Error cu mesajul din Failure',
      build: () {
        repo.feed = const Failed(NetworkFailure());
        return homeCubit();
      },
      act: (c) => c.load(),
      expect: () => [
        const HomeState(status: HomeStatus.loading),
        HomeState(
          status: HomeStatus.error,
          errorMessage: const NetworkFailure().message,
        ),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'Loading -> Empty când API-ul nu trimite programe',
      build: () {
        repo.feed = Success(HomeFeed(
          header: feed.header,
          challenge: feed.challenge,
          featuredPlans: feed.featuredPlans,
          filters: feed.filters,
          programs: const [],
        ));
        return homeCubit();
      },
      act: (c) => c.load(),
      skip: 1,
      verify: (c) => expect(c.state.status, HomeStatus.empty),
    );

    blocTest<HomeCubit, HomeState>(
      'refresh eșuat păstrează datele și setează errorMessage',
      build: homeCubit,
      act: (c) async {
        await c.load();
        repo.feed = const Failed(TimeoutFailure());
        await c.refresh();
      },
      verify: (c) {
        expect(c.state.status, HomeStatus.success);
        expect(c.state.feed, feed);
        expect(c.state.isRefreshing, isFalse);
        expect(c.state.errorMessage, const TimeoutFailure().message);
      },
    );

    blocTest<HomeCubit, HomeState>(
      'căutare + filtru + sortare + favorite',
      build: homeCubit,
      act: (c) async {
        await c.load();
        c.selectFilter('cardio');
        c.search('train');
        c.toggleFavorite('wp003');
        c.toggleFavoritesOnly();
      },
      verify: (c) =>
          expect(c.state.visiblePrograms.map((p) => p.id), ['wp003']),
    );

    blocTest<HomeCubit, HomeState>(
      'sortare după calorii',
      build: homeCubit,
      act: (c) async {
        await c.load();
        c.changeSort(ProgramSort.caloriesDesc);
      },
      verify: (c) => expect(
          c.state.visiblePrograms.map((p) => p.id), ['wp003', 'wp001', 'wp002']),
    );
  });

  group('GymCubit', () {
    blocTest<GymCubit, GymState>(
      'Loading -> Success, iar al doilea load nu mai cere date',
      build: () => GymCubit(GetGymDetails(repo)),
      act: (c) async {
        await c.load();
        await c.load();
      },
      expect: () => [
        const GymState(status: GymStatus.loading),
        GymState(status: GymStatus.success, gym: gymEntity()),
      ],
      verify: (_) => expect(repo.gymCalls, 1),
    );

    blocTest<GymCubit, GymState>(
      'Loading -> Error',
      build: () {
        repo.gym = const Failed(ServerFailure(503));
        return GymCubit(GetGymDetails(repo));
      },
      act: (c) => c.load(),
      expect: () => [
        const GymState(status: GymStatus.loading),
        GymState(
          status: GymStatus.error,
          errorMessage: const ServerFailure(503).message,
        ),
      ],
    );
  });
}
