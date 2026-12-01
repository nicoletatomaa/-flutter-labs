import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/home_feed.dart';
import '../cubits/home/home_cubit.dart';
import '../widgets/category_chip.dart';
import '../widgets/challenge_card.dart';
import '../widgets/featured_plan_card.dart';
import '../widgets/home_header.dart';
import '../widgets/program_card.dart';
import '../widgets/program_toolbar.dart';
import '../widgets/section_title.dart';
import '../widgets/state_views.dart';
import 'gym_details_screen.dart';
import 'program_details_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          // dacă un pull-to-refresh eșuează, datele vechi rămân pe ecran
          // și afișăm eroarea într-un SnackBar
          child: BlocListener<HomeCubit, HomeState>(
            listenWhen: (prev, curr) =>
                curr.status == HomeStatus.success &&
                curr.errorMessage != null &&
                prev.errorMessage != curr.errorMessage,
            listener: (context, state) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
            },
            child: BlocBuilder<HomeCubit, HomeState>(
              // ecranul se reconstruiește doar când se schimbă starea mare;
              // lista de programe are propriul BlocBuilder mai jos
              buildWhen: (prev, curr) =>
                  prev.status != curr.status || prev.feed != curr.feed,
              builder: (context, state) {
                final cubit = context.read<HomeCubit>();
                switch (state.status) {
                  case HomeStatus.initial:
                  case HomeStatus.loading:
                    return const LoadingView();
                  case HomeStatus.error:
                    return MessageView.error(
                      message: state.errorMessage ?? 'Unknown error',
                      onAction: cubit.load,
                    );
                  case HomeStatus.empty:
                    return RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: cubit.refresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 120),
                          MessageView.empty(
                            title: 'No workouts yet',
                            message: 'The server returned no workout programs.',
                            actionLabel: 'Reload',
                            onAction: cubit.load,
                          ),
                        ],
                      ),
                    );
                  case HomeStatus.success:
                    return RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: cubit.refresh,
                      child: _HomeContent(feed: state.feed!),
                    );
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Conținutul în starea Success
// ---------------------------------------------------------------------------

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.feed});

  final HomeFeed feed;

  void _openGym(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const GymDetailsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    const side = EdgeInsets.symmetric(horizontal: 24);

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Padding(
                padding: side,
                child: HomeHeaderView(header: feed.header),
              ),
              const SizedBox(height: 28),
              Padding(
                padding: side,
                child: ChallengeCard(challenge: feed.challenge),
              ),
              const SizedBox(height: 24),
              const Padding(
                padding: side,
                child: SectionTitle('Featured Plan'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 144,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: side,
                  itemCount: feed.featuredPlans.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 16),
                  itemBuilder: (context, i) => FeaturedPlanCard(
                    plan: feed.featuredPlans[i],
                    onStart: () => _openGym(context),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
        const _ProgramsSection(),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// "Workout Programs": căutare, sortare, favorite, filtre și grila
// ---------------------------------------------------------------------------

class _ProgramsSection extends StatelessWidget {
  const _ProgramsSection();

  void _openDetails(BuildContext context, String programId) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProgramDetailsScreen(programId: programId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const side = EdgeInsets.symmetric(horizontal: 24);

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final cubit = context.read<HomeCubit>();
        final filters = state.feed?.filters ?? const [];
        final programs = state.visiblePrograms;

        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: side,
                    child: SectionTitle(
                      'Workout Programs',
                      trailing: state.hasActiveFilters
                          ? 'Clear filters'
                          : '${programs.length} programs',
                      onTrailingTap:
                          state.hasActiveFilters ? cubit.clearFilters : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: side,
                    child: ProgramToolbar(
                      query: state.query,
                      sort: state.sort,
                      favoritesOnly: state.favoritesOnly,
                      onQueryChanged: cubit.search,
                      onSortChanged: cubit.changeSort,
                      onFavoritesOnlyTap: cubit.toggleFavoritesOnly,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 30,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: side,
                      itemCount: filters.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, i) => CategoryChip(
                        label: filters[i].name,
                        selected: filters[i].id == state.filterId,
                        onTap: () => cubit.selectFilter(filters[i].id),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
            if (programs.isEmpty)
              SliverToBoxAdapter(
                child: MessageView.empty(
                  message: state.favoritesOnly && state.favoriteIds.isEmpty
                      ? 'Tap the heart on a workout to add it to favorites.'
                      : 'Try another search or filter.',
                  actionLabel: 'Clear filters',
                  onAction: cubit.clearFilters,
                ),
              )
            else
              SliverPadding(
                padding: side,
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    mainAxisExtent: 184,
                  ),
                  itemCount: programs.length,
                  itemBuilder: (context, i) {
                    final program = programs[i];
                    return ProgramCard(
                      key: ValueKey(program.id),
                      program: program,
                      isFavorite: state.isFavorite(program.id),
                      onTap: () => _openDetails(context, program.id),
                      onFavoriteTap: () => cubit.toggleFavorite(program.id),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
