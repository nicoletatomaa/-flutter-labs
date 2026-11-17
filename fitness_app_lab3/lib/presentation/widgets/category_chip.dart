import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Chip de categorie (All Type / Pilates / ...).
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 30,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.grey100,
          ),
        ),
        child: Text(
          label,
          style: AppText.bodySmallMedium(
            color: selected ? AppColors.white : AppColors.grey400,
          ),
        ),
      ),
    );
  }
}
