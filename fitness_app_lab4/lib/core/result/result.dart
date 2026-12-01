import '../error/failures.dart';

/// Rezultatul unei operații: fie [Success] cu date, fie [Failed] cu un [Failure].
/// Fiind `sealed`, un `switch` pe Result obligă tratarea ambelor cazuri.
sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class Failed<T> extends Result<T> {
  const Failed(this.failure);
  final Failure failure;
}
