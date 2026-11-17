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
  /// JSON-ul nu are acest câmp, așa că îl deducem din titlu.
  final String category;

  /// [filterIds] = id-urile filtrelor din JSON, folosite pentru a deduce
  /// categoria: dacă titlul conține "Yoga" => "yoga", "Cardio" => "cardio" etc.
  factory WorkoutProgram.fromJson(
    Map<String, dynamic> json, {
    Iterable<String> filterIds = const [],
  }) {
    final title = json['title'] as String? ?? '';
    return WorkoutProgram(
      id: json['id'] as String,
      title: title,
      calories: (json['calories'] as num?)?.toInt() ?? 0,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
      isPro: json['isPro'] as bool? ?? false,
      imageUrl: json['imageUrl'] as String? ?? '',
      category: json['category'] as String? ?? _guessCategory(title, filterIds),
    );
  }

  static String _guessCategory(String title, Iterable<String> filterIds) {
    final lower = title.toLowerCase();
    for (final id in filterIds) {
      if (id != 'all' && lower.contains(id)) return id;
    }
    return 'strength';
  }

  @override
  List<Object?> get props =>
      [id, title, calories, durationMinutes, isPro, imageUrl, category];
}
