import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/gym.dart';
import '../cubits/gym/gym_cubit.dart';
import '../widgets/amenity_tile.dart';
import '../widgets/app_network_image.dart';
import '../widgets/primary_button.dart';
import '../widgets/small_widgets.dart';
import '../widgets/state_views.dart';

/// Pagina de detalii a sălii — datele vin de la GET /feed/details.
class GymDetailsScreen extends StatefulWidget {
  const GymDetailsScreen({super.key});

  @override
  State<GymDetailsScreen> createState() => _GymDetailsScreenState();
}

class _GymDetailsScreenState extends State<GymDetailsScreen> {
  @override
  void initState() {
    super.initState();
    // nu face nimic dacă datele sunt deja încărcate
    context.read<GymCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GymCubit, GymState>(
      builder: (context, state) {
        final gym = state.gym;
        if (state.status == GymStatus.success && gym != null) {
          return _GymDetailsView(gym: gym);
        }
        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.white,
            surfaceTintColor: AppColors.white,
          ),
          backgroundColor: AppColors.white,
          body: state.status == GymStatus.error
              ? MessageView.error(
                  message: state.errorMessage ?? 'Unknown error',
                  onAction: () =>
                      context.read<GymCubit>().load(force: true),
                )
              : const LoadingView(message: 'Loading gym...'),
        );
      },
    );
  }
}

class _GymDetailsView extends StatefulWidget {
  const _GymDetailsView({required this.gym});

  final Gym gym;

  @override
  State<_GymDetailsView> createState() => _GymDetailsViewState();
}

class _GymDetailsViewState extends State<_GymDetailsView> {
  // starea "Read more" e doar de UI, deci rămâne locală (nu în Cubit)
  bool _expanded = false;
  late final TapGestureRecognizer _readMoreTap = TapGestureRecognizer()
    ..onTap = () => setState(() => _expanded = !_expanded);

  @override
  void dispose() {
    _readMoreTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gym = widget.gym;
    final padding = MediaQuery.of(context).padding;
    const bottomBarHeight = 108.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // iconițe albe în status bar, fiindcă poza de sus e închisă
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  bottom: bottomBarHeight + padding.bottom + 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Hero(imageUrl: gym.heroImageUrl, topInset: padding.top),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _TitleBlock(gym: gym),
                          const SizedBox(height: 18),
                          Text.rich(
                            TextSpan(
                              style: AppText.bodySmallRegular(),
                              children: [
                                TextSpan(
                                  text: _expanded
                                      ? gym.description
                                      : _short(gym.description),
                                ),
                                TextSpan(
                                  text: _expanded ? ' Show less' : ' Read more',
                                  style: AppText.bodySmallRegular(
                                    color: AppColors.primary,
                                  ),
                                  recognizer: _readMoreTap,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text('Amenities', style: AppText.bodyLargeSemibold()),
                          const SizedBox(height: 16),
                          GridView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              mainAxisExtent: 52,
                            ),
                            itemCount: gym.amenities.length,
                            itemBuilder: (context, i) =>
                                AmenityTile(gym.amenities[i]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _BottomBar(gym: gym, bottomInset: padding.bottom),
            ),
          ],
        ),
      ),
    );
  }

  /// Primele ~100 de caractere, pentru varianta restrânsă.
  String _short(String text) {
    const max = 100;
    if (text.length <= max) return text;
    return '${text.substring(0, max).trimRight()}...';
  }
}

// ---------------------------------------------------------------------------
// Poza mare de sus + butonul înapoi și meniul
// ---------------------------------------------------------------------------

class _Hero extends StatelessWidget {
  const _Hero({required this.imageUrl, required this.topInset});

  final String imageUrl;
  final double topInset;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 350,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppNetworkImage(imageUrl),
          Positioned(
            top: topInset + 16,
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
                const Icon(Icons.more_vert, size: 24, color: AppColors.white),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Rating, titlu, locație (cu linie jos)
// ---------------------------------------------------------------------------

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.gym});

  final Gym gym;

  /// 1232 -> "1,232"
  String _thousands(int n) => n.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.grey100)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.star_rounded, size: 16, color: AppColors.warning),
              const SizedBox(width: 8),
              Text.rich(
                TextSpan(
                  text: '${gym.rating}',
                  style: AppText.bodySmallSemibold(),
                  children: [
                    TextSpan(
                      text: ' (${_thousands(gym.reviewCount)} reviews)',
                      style: AppText.bodySmallRegular(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(gym.name, style: AppText.h4()),
          const SizedBox(height: 8),
          Text(gym.location, style: AppText.bodySmallRegular()),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bara fixă de jos: Total + butonul Reserve
// ---------------------------------------------------------------------------

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.gym, required this.bottomInset});

  final Gym gym;
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(25, 16, 25, math.max(bottomInset, 8) + 16),
      decoration: const BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x1A000000), // negru 10%
            blurRadius: 100,
            offset: Offset(0, -10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total', style: AppText.bodySmallMedium()),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    text: gym.formattedPrice,
                    style: AppText.h6(),
                    children: [
                      TextSpan(
                        text: ' /${gym.pricePeriod}',
                        style: AppText.bodySmallRegular(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: PrimaryButton(
              label: gym.reserveLabel,
              onPressed: gym.reserveEnabled
                  ? () => ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${gym.name} reserved!')),
                      )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
