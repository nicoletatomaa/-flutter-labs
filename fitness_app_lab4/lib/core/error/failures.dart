import 'package:equatable/equatable.dart';

/// Erorile văzute de straturile Domain / Presentation.
/// Conțin un mesaj prietenos care poate fi afișat direct utilizatorului.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class NetworkFailure extends Failure {
  const NetworkFailure()
      : super('No internet connection. Check your network and try again.');
}

class TimeoutFailure extends Failure {
  const TimeoutFailure()
      : super('The server took too long to respond. Please try again.');
}

class ServerFailure extends Failure {
  const ServerFailure(this.statusCode)
      : super('Server error ($statusCode). Please try again later.');

  final int statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

class ParsingFailure extends Failure {
  const ParsingFailure() : super('Received invalid data from the server.');
}

class UnknownFailure extends Failure {
  const UnknownFailure() : super('Something unexpected happened.');
}
