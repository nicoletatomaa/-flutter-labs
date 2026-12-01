import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../../data/datasources/fitness_remote_data_source.dart';
import '../../data/repositories/fitness_repository_impl.dart';
import '../../domain/repositories/fitness_repository.dart';
import '../../domain/usecases/get_gym_details.dart';
import '../../domain/usecases/get_home_feed.dart';
import '../network/api_client.dart';

/// Service locator (Dependency Injection).
/// Aici se "leagă" straturile: Presentation primește use case-uri,
/// use case-urile primesc repository-ul, repository-ul primește data source-ul.
final sl = GetIt.instance;

void configureDependencies() {
  // Core
  sl.registerLazySingleton<http.Client>(http.Client.new);
  sl.registerLazySingleton<ApiClient>(() => ApiClient(client: sl()));

  // Data
  sl.registerLazySingleton<FitnessRemoteDataSource>(
    () => FitnessRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<FitnessRepository>(
    () => FitnessRepositoryImpl(sl()),
  );

  // Domain
  sl.registerLazySingleton(() => GetHomeFeed(sl()));
  sl.registerLazySingleton(() => GetGymDetails(sl()));
}
