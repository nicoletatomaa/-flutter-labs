import '../result/result.dart';

/// Interfața comună pentru toate use case-urile (fără parametri).
abstract interface class UseCase<T> {
  Future<Result<T>> call();
}
