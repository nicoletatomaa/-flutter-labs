import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Iconiță + text mic ("210 kcl", "120 min").
class StatLabel extends StatelessWidget {
  const StatLabel({
    super.key,
    required this.icon,
    required this.text,
    this.color = AppColors.grey200,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color),
        const SizedBox(width: 3),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption(color: color),
          ),
        ),
      ],
    );
  }
}

/// Badge-ul verde "Pro".
class ProBadge extends StatelessWidget {
  const ProBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.workspace_premium_outlined,
              size: 14, color: AppColors.primary),
          const SizedBox(width: 3),
          Text('Pro',
              style: AppText.bodyXSmallMedium(color: AppColors.primary)),
        ],
      ),
    );
  }
}

/// Buton rotund semi-transparent pus peste poze (înapoi, favorite, meniu).
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 48,
    this.iconSize = 24,
    this.iconColor = AppColors.grey25,
    this.background = const Color(0x80FFFFFF), // alb 50%
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final double iconSize;
  final Color iconColor;
  final Color background;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: Icon(icon, size: iconSize, color: iconColor),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

/// Inimioara de favorite (plină = adăugat la favorite).
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onTap,
    this.size = 32,
  });

  final bool isFavorite;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CircleIconButton(
      icon: isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
      iconColor: isFavorite ? AppColors.error : AppColors.white,
      background: const Color(0x4D000000), // negru 30%
      size: size,
      iconSize: size * 0.55,
      onTap: onTap,
      tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
    );
  }
}
