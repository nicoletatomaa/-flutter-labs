import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Titlu de secțiune + text opțional în dreapta ("See All", "3 results").
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.trailing, this.onTrailingTap});

  final String title;
  final String? trailing;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.bodyLargeSemibold(),
          ),
        ),
        const SizedBox(width: 8),
        if (trailing != null)
          GestureDetector(
            onTap: onTrailingTap,
            child: Text(
              trailing!,
              style: onTrailingTap != null
                  ? AppText.bodySmallSemibold(color: AppColors.primary)
                  : AppText.bodySmallMedium(),
            ),
          ),
      ],
    );
  }
}
