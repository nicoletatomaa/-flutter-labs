import 'package:equatable/equatable.dart';

/// Header-ul de pe Home: dată, salut și starea clopoțelului.
class HomeHeader extends Equatable {
  const HomeHeader({
    required this.date,
    required this.greeting,
    required this.hasUnreadNotifications,
  });

  final String date;
  final String greeting;
  final bool hasUnreadNotifications;

  @override
  List<Object?> get props => [date, greeting, hasUnreadNotifications];
}
