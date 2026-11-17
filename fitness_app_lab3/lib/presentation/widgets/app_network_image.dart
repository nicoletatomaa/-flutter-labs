import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Imagine din URL (din JSON) care umple spațiul disponibil.
/// Cât se încarcă / dacă nu există internet se afișează un fundal închis.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage(this.url, {super.key, this.fit = BoxFit.cover});

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(color: AppColors.grey700);
    if (url.isEmpty) return placeholder;

    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (_, child, progress) =>
          progress == null ? child : placeholder,
      errorBuilder: (_, _, _) => const ColoredBox(
        color: AppColors.grey700,
        child: Center(
          child: Icon(Icons.image_not_supported_outlined,
              color: AppColors.grey400),
        ),
      ),
    );
  }
}
