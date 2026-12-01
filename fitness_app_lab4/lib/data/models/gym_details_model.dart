import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/gym.dart';

part 'gym_details_model.g.dart';

// Modelele pentru răspunsul de la GET /feed/details.

@JsonSerializable()
class GymDetailsModel {
  const GymDetailsModel({required this.gym, this.actions});

  final GymModel gym;
  final GymActionsModel? actions;

  factory GymDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$GymDetailsModelFromJson(json);

  Map<String, dynamic> toJson() => _$GymDetailsModelToJson(this);

  Gym toEntity() => Gym(
        id: gym.id,
        name: gym.name,
        location: gym.location,
        heroImageUrl: gym.heroImageUrl,
        rating: gym.rating,
        reviewCount: gym.reviewCount,
        description: gym.description,
        amenities: gym.amenities.map((a) => a.toEntity()).toList(),
        price: gym.pricing?.amount ?? 0,
        pricePeriod: gym.pricing?.period ?? '',
        currency: gym.pricing?.currency ?? 'USD',
        reserveLabel: actions?.reserve?.label ?? 'Reserve',
        reserveEnabled: actions?.reserve?.enabled ?? true,
      );
}

@JsonSerializable()
class GymModel {
  const GymModel({
    required this.id,
    required this.name,
    required this.location,
    required this.heroImageUrl,
    required this.rating,
    required this.reviewCount,
    required this.description,
    required this.amenities,
    this.pricing,
  });

  final String id;
  @JsonKey(defaultValue: '')
  final String name;
  @JsonKey(defaultValue: '')
  final String location;
  @JsonKey(defaultValue: '')
  final String heroImageUrl;
  @JsonKey(defaultValue: 0)
  final double rating;
  @JsonKey(defaultValue: 0)
  final int reviewCount;
  @JsonKey(defaultValue: '')
  final String description;
  @JsonKey(defaultValue: <AmenityModel>[])
  final List<AmenityModel> amenities;
  final PricingModel? pricing;

  factory GymModel.fromJson(Map<String, dynamic> json) =>
      _$GymModelFromJson(json);

  Map<String, dynamic> toJson() => _$GymModelToJson(this);
}

@JsonSerializable()
class AmenityModel {
  const AmenityModel({required this.id, required this.name, this.iconUrl});

  final String id;
  @JsonKey(defaultValue: '')
  final String name;
  final String? iconUrl;

  factory AmenityModel.fromJson(Map<String, dynamic> json) =>
      _$AmenityModelFromJson(json);

  Map<String, dynamic> toJson() => _$AmenityModelToJson(this);

  Amenity toEntity() => Amenity(id: id, name: name);
}

@JsonSerializable()
class PricingModel {
  const PricingModel({
    required this.amount,
    required this.currency,
    required this.period,
    this.formatted,
  });

  @JsonKey(defaultValue: 0)
  final double amount;
  @JsonKey(defaultValue: 'USD')
  final String currency;
  @JsonKey(defaultValue: '')
  final String period;
  final String? formatted;

  factory PricingModel.fromJson(Map<String, dynamic> json) =>
      _$PricingModelFromJson(json);

  Map<String, dynamic> toJson() => _$PricingModelToJson(this);
}

@JsonSerializable()
class GymActionsModel {
  const GymActionsModel({this.reserve});

  final ReserveModel? reserve;

  factory GymActionsModel.fromJson(Map<String, dynamic> json) =>
      _$GymActionsModelFromJson(json);

  Map<String, dynamic> toJson() => _$GymActionsModelToJson(this);
}

@JsonSerializable()
class ReserveModel {
  const ReserveModel({required this.label, required this.enabled});

  @JsonKey(defaultValue: 'Reserve')
  final String label;
  @JsonKey(defaultValue: true)
  final bool enabled;

  factory ReserveModel.fromJson(Map<String, dynamic> json) =>
      _$ReserveModelFromJson(json);

  Map<String, dynamic> toJson() => _$ReserveModelToJson(this);
}
