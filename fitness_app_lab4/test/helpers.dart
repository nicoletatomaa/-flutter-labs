import 'dart:convert';
import 'dart:io';

import 'package:fitness_app_lab4/core/result/result.dart';
import 'package:fitness_app_lab4/data/models/gym_details_model.dart';
import 'package:fitness_app_lab4/data/models/home_feed_model.dart';
import 'package:fitness_app_lab4/domain/entities/gym.dart';
import 'package:fitness_app_lab4/domain/entities/home_feed.dart';
import 'package:fitness_app_lab4/domain/repositories/fitness_repository.dart';

/// Răspunsurile reale ale API-ului, salvate în test/fixtures.
Map<String, dynamic> fixture(String name) =>
    jsonDecode(File('test/fixtures/$name').readAsStringSync())
        as Map<String, dynamic>;

HomeFeed feedEntity() => HomeFeedModel.fromJson(fixture('feed.json')).toEntity();

Gym gymEntity() =>
    GymDetailsModel.fromJson(fixture('feed_details.json')).toEntity();

/// Repository fals: întoarce rezultatele date, cu o mică întârziere.
class FakeFitnessRepository implements FitnessRepository {
  FakeFitnessRepository({
    required this.feed,
    required this.gym,
    this.delay = Duration.zero,
  });

  Result<HomeFeed> feed;
  Result<Gym> gym;
  final Duration delay;
  int feedCalls = 0;
  int gymCalls = 0;

  @override
  Future<Result<HomeFeed>> getHomeFeed() async {
    feedCalls++;
    await Future<void>.delayed(delay);
    return feed;
  }

  @override
  Future<Result<Gym>> getGymDetails() async {
    gymCalls++;
    await Future<void>.delayed(delay);
    return gym;
  }
}
