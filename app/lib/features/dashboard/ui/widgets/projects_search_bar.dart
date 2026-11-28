import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';

/// Filters the projects list by name.
///
/// Chrome-sized: 36px tall so it sits in the header without making the bar feel
/// heavy. Width is the caller's problem — wrap it in a [ConstrainedBox] or let
/// a [Flexible] parent cap it.
class ProjectsSearchBar extends StatelessWidget {
  const ProjectsSearchBar({
    super.key,
    required this.controller,
    required this.focusNode,
    this.showShortcut = true,
  });

  final TextEditingController controller;
  final FocusNode focusNode;

  /// Hide on tight layouts — the chip is a hint, not a control.
  final bool showShortcut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    return ShadInput(
      controller: controller,
      focusNode: focusNode,
      placeholder: const Text('Search projects'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      leading: Padding(
        padding: const EdgeInsets.only(left: UIConstants.sm),
        child: Icon(
          LucideIcons.search,
          size: 16,
          color: colors.mutedForeground,
        ),
      ),
      trailing: showShortcut
          ? Padding(
              padding: const EdgeInsets.only(right: UIConstants.sm),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.muted,
                  borderRadius: BorderRadius.circular(UIConstants.xs),
                  border: Border.all(color: colors.border),
                ),
                child: Text(
                  'Ctrl /',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.mutedForeground,
                    fontSize: 11,
                    height: 1.2,
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
