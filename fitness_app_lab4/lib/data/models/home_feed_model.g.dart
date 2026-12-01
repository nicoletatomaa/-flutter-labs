// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_feed_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HomeFeedModel _$HomeFeedModelFromJson(Map<String, dynamic> json) =>
    HomeFeedModel(
      header: HeaderModel.fromJson(json['header'] as Map<String, dynamic>),
      todaysChallenge: ChallengeModel.fromJson(
        json['todaysChallenge'] as Map<String, dynamic>,
      ),
      featuredPlans:
          (json['featuredPlans'] as List<dynamic>?)
              ?.map(
                (e) => FeaturedPlanModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      workoutPrograms: WorkoutProgramsModel.fromJson(
        json['workoutPrograms'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$HomeFeedModelToJson(HomeFeedModel instance) =>
    <String, dynamic>{
      'header': instance.header.toJson(),
      'todaysChallenge': instance.todaysChallenge.toJson(),
      'featuredPlans': instance.featuredPlans.map((e) => e.toJson()).toList(),
      'workoutPrograms': instance.workoutPrograms.toJson(),
    };

HeaderModel _$HeaderModelFromJson(Map<String, dynamic> json) => HeaderModel(
  date: json['date'] as String? ?? '',
  greeting: json['greeting'] as String? ?? '',
  notification: json['notification'] == null
      ? null
      : NotificationModel.fromJson(
          json['notification'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$HeaderModelToJson(HeaderModel instance) =>
    <String, dynamic>{
      'date': instance.date,
      'greeting': instance.greeting,
      'notification': instance.notification?.toJson(),
    };

NotificationModel _$NotificationModelFromJson(Map<String, dynamic> json) =>
    NotificationModel(
      hasUnread: json['hasUnread'] as bool? ?? false,
      iconUrl: json['iconUrl'] as String?,
    );

Map<String, dynamic> _$NotificationModelToJson(NotificationModel instance) =>
    <String, dynamic>{
      'hasUnread': instance.hasUnread,
      'iconUrl': instance.iconUrl,
    };

ChallengeModel _$ChallengeModelFromJson(Map<String, dynamic> json) =>
    ChallengeModel(
      title: json['title'] as String? ?? '',
      activity: json['activity'] as String? ?? '',
      completed: (json['completed'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      progress: (json['progress'] as num?)?.toDouble(),
      iconUrl: json['iconUrl'] as String?,
    );

Map<String, dynamic> _$ChallengeModelToJson(ChallengeModel instance) =>
    <String, dynamic>{
      'title': instance.title,
      'activity': instance.activity,
      'completed': instance.completed,
      'total': instance.total,
      'progress': instance.progress,
      'iconUrl': instance.iconUrl,
    };

FeaturedPlanModel _$FeaturedPlanModelFromJson(Map<String, dynamic> json) =>
    FeaturedPlanModel(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      duration: json['duration'] as String? ?? '',
      frequency: json['frequency'] as String? ?? '',
      actionLabel: json['actionLabel'] as String? ?? 'Start Now',
      imageUrl: json['imageUrl'] as String? ?? '',
    );

Map<String, dynamic> _$FeaturedPlanModelToJson(FeaturedPlanModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'duration': instance.duration,
      'frequency': instance.frequency,
      'actionLabel': instance.actionLabel,
      'imageUrl': instance.imageUrl,
    };

WorkoutProgramsModel _$WorkoutProgramsModelFromJson(
  Map<String, dynamic> json,
) => WorkoutProgramsModel(
  filters:
      (json['filters'] as List<dynamic>?)
          ?.map((e) => WorkoutFilterModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => WorkoutProgramModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
);

Map<String, dynamic> _$WorkoutProgramsModelToJson(
  WorkoutProgramsModel instance,
) => <String, dynamic>{
  'filters': instance.filters.map((e) => e.toJson()).toList(),
  'items': instance.items.map((e) => e.toJson()).toList(),
};

WorkoutFilterModel _$WorkoutFilterModelFromJson(Map<String, dynamic> json) =>
    WorkoutFilterModel(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      selected: json['selected'] as bool? ?? false,
    );

Map<String, dynamic> _$WorkoutFilterModelToJson(WorkoutFilterModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'selected': instance.selected,
    };

WorkoutProgramModel _$WorkoutProgramModelFromJson(Map<String, dynamic> json) =>
    WorkoutProgramModel(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      calories: (json['calories'] as num?)?.toInt() ?? 0,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
      isPro: json['isPro'] as bool? ?? false,
      imageUrl: json['imageUrl'] as String? ?? '',
      category: json['category'] as String?,
    );

Map<String, dynamic> _$WorkoutProgramModelToJson(
  WorkoutProgramModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'calories': instance.calories,
  'durationMinutes': instance.durationMinutes,
  'isPro': instance.isPro,
  'imageUrl': instance.imageUrl,
  'category': instance.category,
};
