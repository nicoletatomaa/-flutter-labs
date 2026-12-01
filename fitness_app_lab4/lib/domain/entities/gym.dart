import 'package:equatable/equatable.dart';

/// O facilitate a sălii (Showers, Lockers, ...).
class Amenity extends Equatable {
  const Amenity({required this.id, required this.name});

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

/// Datele pentru pagina de detalii a sălii (răspunsul de la GET /feed/details).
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
