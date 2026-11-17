import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Butonul verde din design (Start Now / Reserve / Try again).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 52,
    this.small = false,
  });

  /// Varianta mică din cardul "Featured Plan".
  const PrimaryButton.small({
    super.key,
    required this.label,
    required this.onPressed,
  })  : height = 32,
        small = true;

  final String label;
  final VoidCallback? onPressed;
  final double height;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.grey100,
          elevation: 0,
          minimumSize: Size(small ? 88 : 120, height),
          padding: EdgeInsets.symmetric(horizontal: small ? 16 : 24),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(small ? 6 : 12),
          ),
        ),
        child: Text(
          label,
          style: small
              ? AppText.bodyXSmallSemibold()
              : AppText.bodyMediumSemibold(color: AppColors.white),
        ),
      ),
    );
  }
}
