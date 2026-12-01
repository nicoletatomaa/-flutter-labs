import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/daily_challenge.dart';
import '../../domain/entities/featured_plan.dart';
import '../../domain/entities/home_feed.dart';
import '../../domain/entities/home_header.dart';
import '../../domain/entities/workout_filter.dart';
import '../../domain/entities/workout_program.dart';

part 'home_feed_model.g.dart';

// Modelele (DTO) oglindesc exact structura JSON-ului de la GET /feed.
// fromJson / toJson sunt generate de json_serializable în home_feed_model.g.dart
// (comanda: dart run build_runner build --delete-conflicting-outputs).
// Fiecare model are toEntity(), care îl transformă în entitatea din Domain.

@JsonSerializable()
class HomeFeedModel {
  const HomeFeedModel({
    required this.header,
    required this.todaysChallenge,
    required this.featuredPlans,
    required this.workoutPrograms,
  });

  final HeaderModel header;
  final ChallengeModel todaysChallenge;
  @JsonKey(defaultValue: <FeaturedPlanModel>[])
  final List<FeaturedPlanModel> featuredPlans;
  final WorkoutProgramsModel workoutPrograms;

  factory HomeFeedModel.fromJson(Map<String, dynamic> json) =>
      _$HomeFeedModelFromJson(json);

  Map<String, dynamic> toJson() => _$HomeFeedModelToJson(this);

  HomeFeed toEntity() {
    final filterIds = workoutPrograms.filters.map((f) => f.id).toList();
    return HomeFeed(
      header: header.toEntity(),
      challenge: todaysChallenge.toEntity(),
      featuredPlans: featuredPlans.map((p) => p.toEntity()).toList(),
      filters: workoutPrograms.filters.map((f) => f.toEntity()).toList(),
      programs: workoutPrograms.items
          .map((p) => p.toEntity(filterIds: filterIds))
          .toList(),
    );
  }
}

@JsonSerializable()
class HeaderModel {
  const HeaderModel({
    required this.date,
    required this.greeting,
    this.notification,
  });

  @JsonKey(defaultValue: '')
  final String date;
  @JsonKey(defaultValue: '')
  final String greeting;
  final NotificationModel? notification;

  factory HeaderModel.fromJson(Map<String, dynamic> json) =>
      _$HeaderModelFromJson(json);

  Map<String, dynamic> toJson() => _$HeaderModelToJson(this);

  HomeHeader toEntity() => HomeHeader(
        date: date,
        greeting: greeting,
        hasUnreadNotifications: notification?.hasUnread ?? false,
      );
}

@JsonSerializable()
class NotificationModel {
  const NotificationModel({required this.hasUnread, this.iconUrl});

  @JsonKey(defaultValue: false)
  final bool hasUnread;
  final String? iconUrl;

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationModelFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationModelToJson(this);
}

@JsonSerializable()
class ChallengeModel {
  const ChallengeModel({
    required this.title,
    required this.activity,
    required this.completed,
    required this.total,
    this.progress,
    this.iconUrl,
  });

  @JsonKey(defaultValue: '')
  final String title;
  @JsonKey(defaultValue: '')
  final String activity;
  @JsonKey(defaultValue: 0)
  final int completed;
  @JsonKey(defaultValue: 0)
  final int total;
  final double? progress;
  final String? iconUrl;

  factory ChallengeModel.fromJson(Map<String, dynamic> json) =>
      _$ChallengeModelFromJson(json);

  Map<String, dynamic> toJson() => _$ChallengeModelToJson(this);

  DailyChallenge toEntity() => DailyChallenge(
        title: title,
        activity: activity,
        completed: completed,
        total: total,
        // dacă lipsește progress îl calculăm din completed / total
        progress: (progress ?? (total == 0 ? 0 : completed / total))
            .clamp(0.0, 1.0)
            .toDouble(),
      );
}

@JsonSerializable()
class FeaturedPlanModel {
  const FeaturedPlanModel({
    required this.id,
    required this.title,
    required this.duration,
    required this.frequency,
    required this.actionLabel,
    required this.imageUrl,
  });

  final String id;
  @JsonKey(defaultValue: '')
  final String title;
  @JsonKey(defaultValue: '')
  final String duration;
  @JsonKey(defaultValue: '')
  final String frequency;
  @JsonKey(defaultValue: 'Start Now')
  final String actionLabel;
  @JsonKey(defaultValue: '')
  final String imageUrl;

  factory FeaturedPlanModel.fromJson(Map<String, dynamic> json) =>
      _$FeaturedPlanModelFromJson(json);

  Map<String, dynamic> toJson() => _$FeaturedPlanModelToJson(this);

  FeaturedPlan toEntity() => FeaturedPlan(
        id: id,
        title: title,
        duration: duration,
        frequency: frequency,
        actionLabel: actionLabel,
        imageUrl: imageUrl,
      );
}

@JsonSerializable()
class WorkoutProgramsModel {
  const WorkoutProgramsModel({required this.filters, required this.items});

  @JsonKey(defaultValue: <WorkoutFilterModel>[])
  final List<WorkoutFilterModel> filters;
  @JsonKey(defaultValue: <WorkoutProgramModel>[])
  final List<WorkoutProgramModel> items;

  factory WorkoutProgramsModel.fromJson(Map<String, dynamic> json) =>
      _$WorkoutProgramsModelFromJson(json);

  Map<String, dynamic> toJson() => _$WorkoutProgramsModelToJson(this);
}

@JsonSerializable()
class WorkoutFilterModel {
  const WorkoutFilterModel({
    required this.id,
    required this.name,
    required this.selected,
  });

  final String id;
  @JsonKey(defaultValue: '')
  final String name;
  @JsonKey(defaultValue: false)
  final bool selected;

  factory WorkoutFilterModel.fromJson(Map<String, dynamic> json) =>
      _$WorkoutFilterModelFromJson(json);

  Map<String, dynamic> toJson() => _$WorkoutFilterModelToJson(this);

  WorkoutFilter toEntity() => WorkoutFilter(id: id, name: name);
}

@JsonSerializable()
class WorkoutProgramModel {
  const WorkoutProgramModel({
    required this.id,
    required this.title,
    required this.calories,
    required this.durationMinutes,
    required this.isPro,
    required this.imageUrl,
    this.category,
  });

  final String id;
  @JsonKey(defaultValue: '')
  final String title;
  @JsonKey(defaultValue: 0)
  final int calories;
  @JsonKey(defaultValue: 0)
  final int durationMinutes;
  @JsonKey(defaultValue: false)
  final bool isPro;
  @JsonKey(defaultValue: '')
  final String imageUrl;

  /// API-ul nu trimite (încă) categoria; dacă o va trimite, o folosim direct.
  final String? category;

  factory WorkoutProgramModel.fromJson(Map<String, dynamic> json) =>
      _$WorkoutProgramModelFromJson(json);

  Map<String, dynamic> toJson() => _$WorkoutProgramModelToJson(this);

  /// [filterIds] = id-urile filtrelor primite de la API; dacă lipsește
  /// categoria o deducem din titlu ("Yoga" => yoga, "Cardio ..." => cardio).
  WorkoutProgram toEntity({Iterable<String> filterIds = const []}) =>
      WorkoutProgram(
        id: id,
        title: title,
        calories: calories,
        durationMinutes: durationMinutes,
        isPro: isPro,
        imageUrl: imageUrl,
        category: category ?? _guessCategory(title, filterIds),
      );

  static String _guessCategory(String title, Iterable<String> filterIds) {
    final lower = title.toLowerCase();
    for (final id in filterIds) {
      if (id != WorkoutFilter.allId && lower.contains(id)) return id;
    }
    return 'strength';
  }
}
