import 'package:equatable/equatable.dart';

/// Un chip de filtrare (All Type / Pilates / Cardio / ...).
class WorkoutFilter extends Equatable {
  const WorkoutFilter({required this.id, required this.name});

  /// Id-ul filtrului care afișează toate programele.
  static const allId = 'all';

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}
