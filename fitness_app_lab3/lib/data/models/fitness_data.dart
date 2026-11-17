import 'package:equatable/equatable.dart';

import 'daily_challenge.dart';
import 'featured_plan.dart';
import 'gym.dart';
import 'home_header.dart';
import 'workout_filter.dart';
import 'workout_program.dart';

/// Tot conținutul fișierului assets/data/fitness_data.json.
class FitnessData extends Equatable {
  const FitnessData({
    required this.header,
    required this.challenge,
    required this.featuredPlans,
    required this.filters,
    required this.programs,
    required this.gym,
  });

  final HomeHeader header;
  final DailyChallenge challenge;
  final List<FeaturedPlan> featuredPlans;
  final List<WorkoutFilter> filters;
  final List<WorkoutProgram> programs;
  final Gym gym;

  factory FitnessData.fromJson(Map<String, dynamic> json) {
    final home = json['fitnessHomePage'] as Map<String, dynamic>;
    final workout = home['workoutPrograms'] as Map<String, dynamic>? ?? {};

    final filters = (workout['filters'] as List<dynamic>? ?? [])
        .map((e) => WorkoutFilter.fromJson(e as Map<String, dynamic>))
        .toList();
    final filterIds = filters.map((f) => f.id).toList();

    return FitnessData(
      header: HomeHeader.fromJson(home['header'] as Map<String, dynamic>),
      challenge: DailyChallenge.fromJson(
          home['todaysChallenge'] as Map<String, dynamic>),
      featuredPlans: (home['featuredPlans'] as List<dynamic>? ?? [])
          .map((e) => FeaturedPlan.fromJson(e as Map<String, dynamic>))
          .toList(),
      filters: filters,
      programs: (workout['items'] as List<dynamic>? ?? [])
          .map((e) => WorkoutProgram.fromJson(
                e as Map<String, dynamic>,
                filterIds: filterIds,
              ))
          .toList(),
      gym: Gym.fromPageJson(
          json['fitnessGymDetailsPage'] as Map<String, dynamic>),
    );
  }

  @override
  List<Object?> get props =>
      [header, challenge, featuredPlans, filters, programs, gym];
}
