import 'package:equatable/equatable.dart';

/// O facilitate a sălii (Showers, Lockers, ...).
class Amenity extends Equatable {
  const Amenity({required this.id, required this.name});

  final String id;
  final String name;

  factory Amenity.fromJson(Map<String, dynamic> json) {
    return Amenity(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [id, name];
}

/// Datele pentru pagina de detalii a sălii (fitnessGymDetailsPage).
class Gym extends Equatable {
  const Gym({
    required this.id,
    required this.name,
    required this.location,
    required this.heroImageUrl,
    required this.rating,
    required this.reviewCount,
    required this.description,
    required this.amenities,
    required this.price,
    required this.pricePeriod,
    required this.currency,
    required this.reserveLabel,
    required this.reserveEnabled,
  });

  final String id;
  final String name;
  final String location;
  final String heroImageUrl;
  final double rating;
  final int reviewCount;
  final String description;
  final List<Amenity> amenities;
  final double price;
  final String pricePeriod;
  final String currency;
  final String reserveLabel;
  final bool reserveEnabled;

  /// "$69.00"
  String get formattedPrice {
    final symbol = currency == 'USD' ? '\$' : '$currency ';
    return '$symbol${price.toStringAsFixed(2)}';
  }

  /// Primește tot obiectul "fitnessGymDetailsPage" (gym + actions).
  factory Gym.fromPageJson(Map<String, dynamic> json) {
    final gym = json['gym'] as Map<String, dynamic>;
    final pricing = gym['pricing'] as Map<String, dynamic>? ?? {};
    final actions = json['actions'] as Map<String, dynamic>? ?? {};
    final reserve = actions['reserve'] as Map<String, dynamic>? ?? {};

    return Gym(
      id: gym['id'] as String,
      name: gym['name'] as String? ?? '',
      location: gym['location'] as String? ?? '',
      heroImageUrl: gym['heroImageUrl'] as String? ?? '',
      rating: (gym['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (gym['reviewCount'] as num?)?.toInt() ?? 0,
      description: gym['description'] as String? ?? '',
      amenities: (gym['amenities'] as List<dynamic>? ?? [])
          .map((e) => Amenity.fromJson(e as Map<String, dynamic>))
          .toList(),
      price: (pricing['amount'] as num?)?.toDouble() ?? 0,
      pricePeriod: pricing['period'] as String? ?? '',
      currency: pricing['currency'] as String? ?? 'USD',
      reserveLabel: reserve['label'] as String? ?? 'Reserve',
      reserveEnabled: reserve['enabled'] as bool? ?? true,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        location,
        heroImageUrl,
        rating,
        reviewCount,
        description,
        amenities,
        price,
        pricePeriod,
        currency,
        reserveLabel,
        reserveEnabled,
      ];
}
