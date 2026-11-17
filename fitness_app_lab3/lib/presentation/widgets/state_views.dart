import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'primary_button.dart';

/// Starea Loading.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message = 'Loading workouts...'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              strokeWidth: 4,
              color: AppColors.primary,
              backgroundColor: AppColors.primary50,
              strokeCap: StrokeCap.round,
            ),
          ),
          const SizedBox(height: 16),
          Text(message, style: AppText.bodySmallMedium()),
        ],
      ),
    );
  }
}

/// Ecran cu iconiță + titlu + mesaj + buton opțional.
/// Folosit pentru stările Empty și Error.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.iconColor = AppColors.primary,
    this.iconBackground = AppColors.primary50,
  });

  /// Starea Empty (nu există date / niciun rezultat).
  const MessageView.empty({
    super.key,
    this.title = 'No workouts found',
    this.message = 'Try another search or filter.',
    this.actionLabel,
    this.onAction,
  })  : icon = Icons.search_off_rounded,
        iconColor = AppColors.grey400,
        iconBackground = AppColors.grey25;

  /// Starea Error.
  const MessageView.error({
    super.key,
    required this.message,
    this.title = 'Something went wrong',
    this.actionLabel = 'Try again',
    this.onAction,
  })  : icon = Icons.error_outline_rounded,
        iconColor = AppColors.error,
        iconBackground = const Color(0xFFFCE8EC);

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color iconColor;
  final Color iconBackground;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: iconBackground,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 36, color: iconColor),
            ),
            const SizedBox(height: 16),
            Text(title, style: AppText.h6(), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              message,
              style: AppText.bodySmallRegular(),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              PrimaryButton(
                label: actionLabel!,
                onPressed: onAction,
                height: 44,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
