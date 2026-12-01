import 'package:flutter/foundation.dart';

import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../core/result/result.dart';
import '../../domain/entities/gym.dart';
import '../../domain/entities/home_feed.dart';
import '../../domain/repositories/fitness_repository.dart';
import '../datasources/fitness_remote_data_source.dart';

/// Implementarea repository-ului din Domain.
/// 1. cere datele de la data source (Model-uri JSON)
/// 2. le transformă în entități (toEntity)
/// 3. transformă excepțiile tehnice în Failure-uri cu mesaje pentru UI
class FitnessRepositoryImpl implements FitnessRepository {
  const FitnessRepositoryImpl(this._remote);

  final FitnessRemoteDataSource _remote;

  @override
  Future<Result<HomeFeed>> getHomeFeed() =>
      _guard(() async => (await _remote.getHomeFeed()).toEntity());

  @override
  Future<Result<Gym>> getGymDetails() =>
      _guard(() async => (await _remote.getGymDetails()).toEntity());

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on NetworkException {
      return const Failed(NetworkFailure());
    } on RequestTimeoutException {
      return const Failed(TimeoutFailure());
    } on ServerException catch (e) {
      return Failed(ServerFailure(e.statusCode));
    } on ParsingException catch (e) {
      debugPrint('Parsing error: $e');
      return const Failed(ParsingFailure());
    } catch (e) {
      debugPrint('Unexpected error: $e');
      return const Failed(UnknownFailure());
    }
  }
}
