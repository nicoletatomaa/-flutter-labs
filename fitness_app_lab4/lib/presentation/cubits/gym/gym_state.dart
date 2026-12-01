import 'package:equatable/equatable.dart';

import '../../../domain/entities/gym.dart';

enum GymStatus { initial, loading, success, error }

class GymState extends Equatable {
  const GymState({
    this.status = GymStatus.initial,
    this.gym,
    this.errorMessage,
  });

  final GymStatus status;
  final Gym? gym;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, gym, errorMessage];
}
