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

  /// Valoare între 0 și 1 (pentru inelul de progres).
  final double progress;

  @override
  List<Object?> get props => [title, activity, completed, total, progress];
}
