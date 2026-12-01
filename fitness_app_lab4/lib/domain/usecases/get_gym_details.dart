import '../../core/result/result.dart';
import '../../core/usecase/usecase.dart';
import '../entities/gym.dart';
import '../repositories/fitness_repository.dart';

/// Use case: preia detaliile sălii de sport.
class GetGymDetails implements UseCase<Gym> {
  const GetGymDetails(this._repository);

  final FitnessRepository _repository;

  @override
  Future<Result<Gym>> call() => _repository.getGymDetails();
}
