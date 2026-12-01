import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/featured_plan.dart';
import 'app_network_image.dart';
import 'primary_button.dart';

/// Card "Featured Plan" (296 x 144).
class FeaturedPlanCard extends StatelessWidget {
  const FeaturedPlanCard({super.key, required this.plan, required this.onStart});

  final FeaturedPlan plan;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 296,
        height: 144,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppNetworkImage(plan.imageUrl),
            // ușor întunecat ca textul alb să se citească pe orice poză
            const ColoredBox(color: Color(0x33000000)),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.h6(color: AppColors.white),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.fitness_center,
                              size: 16, color: AppColors.white),
                          const SizedBox(width: 4),
                          Text(plan.duration,
                              style: AppText.bodyXSmallRegular()),
                          const SizedBox(width: 8),
                          Container(
                            width: 4,
                            height: 4,
                            decoration: const BoxDecoration(
                              color: AppColors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(plan.frequency,
                              style: AppText.bodyXSmallRegular()),
                        ],
                      ),
                    ],
                  ),
                  PrimaryButton.small(
                    label: plan.actionLabel,
                    onPressed: onStart,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
