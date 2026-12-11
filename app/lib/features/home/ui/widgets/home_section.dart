import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';

/// A titled group with an optional "See all" link.
///
/// Sections are presentational: the screen resolves the data and decides
/// whether a section collapses entirely.
class HomeSection extends StatelessWidget {
  const HomeSection({
    super.key,
    required this.title,
    required this.child,
    this.seeAllLabel,
    this.onSeeAll,
  });

  final String title;
  final Widget child;
  final String? seeAllLabel;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final shad = ShadTheme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: UIConstants.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: shad.textTheme.large.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (seeAllLabel != null && onSeeAll != null)
                ShadButton.ghost(
                  size: ShadButtonSize.sm,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  onPressed: onSeeAll,
                  trailing: const Icon(LucideIcons.chevronRight, size: 14),
                  child: Text(
                    seeAllLabel!,
                    style: shad.textTheme.small.copyWith(
                      fontSize: 13,
                      color: shad.colorScheme.mutedForeground,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: UIConstants.md),
          child,
        ],
      ),
    );
  }
}
