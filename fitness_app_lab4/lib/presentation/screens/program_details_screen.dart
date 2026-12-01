import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/gym.dart';
import '../../domain/entities/workout_program.dart';
import '../cubits/gym/gym_cubit.dart';
import '../cubits/home/home_cubit.dart';
import '../widgets/app_network_image.dart';
import '../widgets/primary_button.dart';
import '../widgets/small_widgets.dart';
import '../widgets/state_views.dart';
import 'gym_details_screen.dart';

/// Pagina de detalii a unui program. Citește programul din HomeCubit,
/// așa că butonul de favorite e sincronizat cu ecranul Home.
class ProgramDetailsScreen extends StatelessWidget {
  const ProgramDetailsScreen({super.key, required this.programId});

  final String programId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final program = state.programById(programId);
        if (program == null) {
          return Scaffold(
            appBar: AppBar(backgroundColor: AppColors.white),
            body: const MessageView.empty(
              title: 'Workout not found',
              message: 'This workout is no longer available.',
            ),
          );
        }
        return _ProgramDetailsView(
          program: program,
          categoryName: state.feed!.filters
              .where((f) => f.id == program.category)
              .map((f) => f.name)
              .firstOrNull,
          isFavorite: state.isFavorite(program.id),
          onFavoriteTap: () =>
              context.read<HomeCubit>().toggleFavorite(program.id),
        );
      },
    );
  }
}

class _ProgramDetailsView extends StatefulWidget {
  const _ProgramDetailsView({
    required this.program,
    required this.categoryName,
    required this.isFavorite,
    required this.onFavoriteTap,
  });

  final WorkoutProgram program;
  final String? categoryName;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;

  @override
  State<_ProgramDetailsView> createState() => _ProgramDetailsViewState();
}

class _ProgramDetailsViewState extends State<_ProgramDetailsView> {
  @override
  void initState() {
    super.initState();
    // secțiunea "Available at" are nevoie de datele sălii (GET /feed/details)
    context.read<GymCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final program = widget.program;
    final categoryName = widget.categoryName;
    final isFavorite = widget.isFavorite;
    final onFavoriteTap = widget.onFavoriteTap;
    final padding = MediaQuery.of(context).padding;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 350,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: 'program-${program.id}',
                      child: AppNetworkImage(program.imageUrl),
                    ),
                    Positioned(
                      top: padding.top + 16,
                      left: 24,
                      right: 24,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CircleIconButton(
                            icon: Icons.arrow_back,
                            tooltip: 'Back',
                            onTap: () => Navigator.of(context).maybePop(),
                          ),
                          FavoriteButton(
                            key: const Key('detailsFavoriteButton'),
                            isFavorite: isFavorite,
                            onTap: onFavoriteTap,
                            size: 48,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (categoryName != null)
                          Text(categoryName,
                              style: AppText.bodySmallMedium(
                                  color: AppColors.primary)),
                        if (categoryName != null && program.isPro)
                          const SizedBox(width: 8),
                        if (program.isPro) const ProBadge(),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(program.title, style: AppText.h4()),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _InfoTile(
                            icon: Icons.local_fire_department_outlined,
                            value: '${program.calories}',
                            label: 'kcal',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _InfoTile(
                            icon: Icons.access_time,
                            value: '${program.durationMinutes}',
                            label: 'min',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _InfoTile(
                            icon: Icons.workspace_premium_outlined,
                            value: program.isPro ? 'Pro' : 'Free',
                            label: 'plan',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text('Available at', style: AppText.bodyLargeSemibold()),
                    const SizedBox(height: 12),
                    BlocBuilder<GymCubit, GymState>(
                      builder: (context, gymState) {
                        final gym = gymState.gym;
                        if (gym != null) {
                          return _GymTile(
                            gym: gym,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const GymDetailsScreen(),
                              ),
                            ),
                          );
                        }
                        if (gymState.status == GymStatus.error) {
                          return _GymTileError(
                            message: gymState.errorMessage ?? 'Unknown error',
                            onRetry: () =>
                                context.read<GymCubit>().load(force: true),
                          );
                        }
                        return const _GymTileLoading();
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: padding.bottom + 24),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: PrimaryButton(
            label: 'Start Workout',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${program.title} started!')),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.grey25,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.grey100),
      ),
      child: Column(
        children: [
          Icon(icon, size: 22, color: AppColors.primary),
          const SizedBox(height: 6),
          Text(value, style: AppText.bodyMediumSemibold()),
          Text(label, style: AppText.bodyXSmallRegular(color: AppColors.grey400)),
        ],
      ),
    );
  }
}

class _GymTile extends StatelessWidget {
  const _GymTile({required this.gym, required this.onTap});

  final Gym gym;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.grey100),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 64,
                height: 64,
                child: AppNetworkImage(gym.heroImageUrl),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(gym.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodyMediumSemibold()),
                  const SizedBox(height: 2),
                  Text(gym.location, style: AppText.bodySmallRegular()),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 16, color: AppColors.warning),
                      const SizedBox(width: 4),
                      Text('${gym.rating}', style: AppText.bodySmallSemibold()),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.grey400),
          ],
        ),
      ),
    );
  }
}

/// Placeholder cât timp se încarcă datele sălii.
class _GymTileLoading extends StatelessWidget {
  const _GymTileLoading();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.grey100),
      ),
      child: const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 3,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

/// Eroare la încărcarea sălii, cu buton de reîncercare.
class _GymTileError extends StatelessWidget {
  const _GymTileError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.grey100),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(message, style: AppText.bodySmallRegular()),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(
              'Retry',
              style: AppText.bodySmallSemibold(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
