import '../../core/constants/api_constants.dart';
import '../../core/error/exceptions.dart';
import '../../core/network/api_client.dart';
import '../models/gym_details_model.dart';
import '../models/home_feed_model.dart';

/// Sursa de date de la distanță (serviciul Web REST).
abstract interface class FitnessRemoteDataSource {
  /// GET /feed
  Future<HomeFeedModel> getHomeFeed();

  /// GET /feed/details
  Future<GymDetailsModel> getGymDetails();
}

class FitnessRemoteDataSourceImpl implements FitnessRemoteDataSource {
  const FitnessRemoteDataSourceImpl(this._client);

  final ApiClient _client;

  @override
  Future<HomeFeedModel> getHomeFeed() async {
    final json = await _client.getJson(ApiConstants.feed);
    return _parse(() => HomeFeedModel.fromJson(json));
  }

  @override
  Future<GymDetailsModel> getGymDetails() async {
    final json = await _client.getJson(ApiConstants.feedDetails);
    return _parse(() => GymDetailsModel.fromJson(json));
  }

  /// Dacă JSON-ul nu are structura așteptată (lipsește un câmp obligatoriu,
  /// tip greșit), codul generat aruncă TypeError / CheckedFromJsonException.
  T _parse<T>(T Function() parse) {
    try {
      return parse();
    } on ParsingException {
      rethrow;
    } catch (e) {
      throw ParsingException(e.toString());
    }
  }
}
