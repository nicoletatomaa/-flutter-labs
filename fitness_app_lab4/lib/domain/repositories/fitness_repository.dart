import '../../core/result/result.dart';
import '../entities/gym.dart';
import '../entities/home_feed.dart';

/// Contractul stratului Domain. Nu știe nimic despre HTTP sau JSON;
/// implementarea concretă este în data/repositories.
abstract interface class FitnessRepository {
  Future<Result<HomeFeed>> getHomeFeed();

  Future<Result<Gym>> getGymDetails();
}
