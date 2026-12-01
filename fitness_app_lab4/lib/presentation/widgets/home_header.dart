import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/home_header.dart';

/// Header: dată, salut, clopoțel cu punct roșu.
class HomeHeaderView extends StatelessWidget {
  const HomeHeaderView({super.key, required this.header});

  final HomeHeader header;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(header.date, style: AppText.bodySmallRegular()),
            const SizedBox(height: 4),
            Text(header.greeting, style: AppText.h6()),
          ],
        ),
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.grey100),
          ),
          child: Stack(
            children: [
              const Center(
                child: Icon(
                  Icons.notifications_none_rounded,
                  size: 24,
                  color: AppColors.grey900,
                ),
              ),
              if (header.hasUnreadNotifications)
                Positioned(
                  left: 25,
                  top: 15,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
