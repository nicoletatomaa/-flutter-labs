import 'package:equatable/equatable.dart';

/// Card din secțiunea "Featured Plan".
class FeaturedPlan extends Equatable {
  const FeaturedPlan({
    required this.id,
    required this.title,
    required this.duration,
    required this.frequency,
    required this.actionLabel,
    required this.imageUrl,
  });

  final String id;
  final String title;
  final String duration;
  final String frequency;
  final String actionLabel;
  final String imageUrl;

  @override
  List<Object?> get props =>
      [id, title, duration, frequency, actionLabel, imageUrl];
}
