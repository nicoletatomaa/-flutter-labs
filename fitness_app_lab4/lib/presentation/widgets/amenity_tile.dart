import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/gym.dart';

/// Pătrățel cu o facilitate a sălii.
class AmenityTile extends StatelessWidget {
  const AmenityTile(this.amenity, {super.key});

  final Amenity amenity;

  static const _icons = {
    'showers': Icons.shower_outlined,
    'lockers': Icons.view_agenda_outlined,
    'wifi': Icons.wifi_rounded,
    'parking': Icons.local_parking_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.grey25,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.grey100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icons[amenity.id] ?? Icons.check_circle_outline,
              size: 20, color: AppColors.grey400),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              amenity.name,
              overflow: TextOverflow.ellipsis,
              style: AppText.bodySmallRegular(),
            ),
          ),
        ],
      ),
    );
  }
}
