import 'package:equatable/equatable.dart';

/// Un program din grila "Workout Programs".
class WorkoutProgram extends Equatable {
  const WorkoutProgram({
    required this.id,
    required this.title,
    required this.calories,
    required this.durationMinutes,
    required this.isPro,
    required this.imageUrl,
    required this.category,
  });

  final String id;
  final String title;
  final int calories;
  final int durationMinutes;
  final bool isPro;
  final String imageUrl;

  /// Id-ul filtrului din care face parte (ex. "yoga", "cardio").
  final String category;

  @override
  List<Object?> get props =>
      [id, title, calories, durationMinutes, isPro, imageUrl, category];
}
