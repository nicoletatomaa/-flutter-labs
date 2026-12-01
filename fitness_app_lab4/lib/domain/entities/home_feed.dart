import 'package:equatable/equatable.dart';

import 'daily_challenge.dart';
import 'featured_plan.dart';
import 'home_header.dart';
import 'workout_filter.dart';
import 'workout_program.dart';

/// Tot conținutul ecranului Home (răspunsul de la GET /feed).
class HomeFeed extends Equatable {
  const HomeFeed({
    required this.header,
    required this.challenge,
    required this.featuredPlans,
    required this.filters,
    required this.programs,
  });

  final HomeHeader header;
  final DailyChallenge challenge;
  final List<FeaturedPlan> featuredPlans;
  final List<WorkoutFilter> filters;
  final List<WorkoutProgram> programs;

  @override
  List<Object?> get props =>
      [header, challenge, featuredPlans, filters, programs];
}
