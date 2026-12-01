import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/daily_challenge.dart';

/// Cardul negru "Today's Challenge" cu inel de progres.
class ChallengeCard extends StatelessWidget {
  const ChallengeCard({super.key, required this.challenge});

  final DailyChallenge challenge;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.grey900,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  challenge.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodySmallRegular(color: AppColors.grey300),
                ),
                const SizedBox(height: 4),
                Text(
                  challenge.activity,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.h6(color: AppColors.white),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 50,
            height: 50,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: CircularProgressIndicator(
                    value: challenge.progress,
                    strokeWidth: 5,
                    backgroundColor: AppColors.grey700,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(AppColors.primary),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Text(
                  '${challenge.completed}/${challenge.total}',
                  style: AppText.bodyXSmallMedium(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
