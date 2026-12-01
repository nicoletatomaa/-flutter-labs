import '../../core/result/result.dart';
import '../../core/usecase/usecase.dart';
import '../entities/home_feed.dart';
import '../repositories/fitness_repository.dart';

/// Use case: preia datele pentru ecranul Home.
class GetHomeFeed implements UseCase<HomeFeed> {
  const GetHomeFeed(this._repository);

  final FitnessRepository _repository;

  @override
  Future<Result<HomeFeed>> call() => _repository.getHomeFeed();
}
