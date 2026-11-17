import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../logic/home/home_state.dart';

/// Rândul cu: câmp de căutare + buton sortare + buton "doar favorite".
class ProgramToolbar extends StatefulWidget {
  const ProgramToolbar({
    super.key,
    required this.query,
    required this.sort,
    required this.favoritesOnly,
    required this.onQueryChanged,
    required this.onSortChanged,
    required this.onFavoritesOnlyTap,
  });

  final String query;
  final ProgramSort sort;
  final bool favoritesOnly;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<ProgramSort> onSortChanged;
  final VoidCallback onFavoritesOnlyTap;

  @override
  State<ProgramToolbar> createState() => _ProgramToolbarState();
}

class _ProgramToolbarState extends State<ProgramToolbar> {
  late final _controller = TextEditingController(text: widget.query);

  @override
  void didUpdateWidget(covariant ProgramToolbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // dacă starea a fost resetată din afară (ex. "Clear filters")
    if (widget.query != _controller.text) _controller.text = widget.query;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 44,
            child: TextField(
              key: const Key('searchField'),
              controller: _controller,
              onChanged: widget.onQueryChanged,
              textInputAction: TextInputAction.search,
              style: AppText.bodySmallMedium(color: AppColors.grey900),
              decoration: InputDecoration(
                hintText: 'Search workouts',
                hintStyle: AppText.bodySmallRegular(color: AppColors.grey300),
                prefixIcon: const Icon(Icons.search_rounded,
                    size: 20, color: AppColors.grey400),
                suffixIcon: widget.query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded,
                            size: 18, color: AppColors.grey400),
                        onPressed: () => widget.onQueryChanged(''),
                      ),
                filled: true,
                fillColor: AppColors.grey25,
                contentPadding: EdgeInsets.zero,
                border: _border(AppColors.grey100),
                enabledBorder: _border(AppColors.grey100),
                focusedBorder: _border(AppColors.primary),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        PopupMenuButton<ProgramSort>(
          key: const Key('sortButton'),
          tooltip: 'Sort',
          initialValue: widget.sort,
          onSelected: widget.onSortChanged,
          color: AppColors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          itemBuilder: (_) => [
            for (final s in ProgramSort.values)
              PopupMenuItem(
                value: s,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.label,
                        style: AppText.bodySmallMedium(
                          color: s == widget.sort
                              ? AppColors.primary
                              : AppColors.grey900,
                        ),
                      ),
                    ),
                    if (s == widget.sort)
                      const Icon(Icons.check_rounded,
                          size: 18, color: AppColors.primary),
                  ],
                ),
              ),
          ],
          child: _SquareIcon(
            icon: Icons.swap_vert_rounded,
            active: widget.sort != ProgramSort.recommended,
          ),
        ),
        const SizedBox(width: 8),
        Tooltip(
          message: 'Show favorites only',
          child: GestureDetector(
            key: const Key('favoritesOnlyButton'),
            onTap: widget.onFavoritesOnlyTap,
            child: _SquareIcon(
              icon: widget.favoritesOnly
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              active: widget.favoritesOnly,
            ),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: color),
      );
}

class _SquareIcon extends StatelessWidget {
  const _SquareIcon({required this.icon, required this.active});

  final IconData icon;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: active ? AppColors.primary : AppColors.grey25,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: active ? AppColors.primary : AppColors.grey100,
        ),
      ),
      child: Icon(icon,
          size: 20, color: active ? AppColors.white : AppColors.grey400),
    );
  }
}
