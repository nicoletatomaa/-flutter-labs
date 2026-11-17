import 'package:equatable/equatable.dart';

/// Cardul "Today's Challenge".
class DailyChallenge extends Equatable {
  const DailyChallenge({
    required this.title,
    required this.activity,
    required this.completed,
    required this.total,
    required this.progress,
  });

  final String title;
  final String activity;
  final int completed;
  final int total;
  final double progress;

  factory DailyChallenge.fromJson(Map<String, dynamic> json) {
    final completed = (json['completed'] as num?)?.toInt() ?? 0;
    final total = (json['total'] as num?)?.toInt() ?? 0;
    return DailyChallenge(
      title: json['title'] as String? ?? '',
      activity: json['activity'] as String? ?? '',
      completed: completed,
      total: total,
      // dacă lipsește progress îl calculăm din completed / total
      progress: (json['progress'] as num?)?.toDouble() ??
          (total == 0 ? 0 : completed / total),
    );
  }

  @override
  List<Object?> get props => [title, activity, completed, total, progress];
}
