import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/feedback/state_illustration.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';

/// Empty result for a filtered view — search, status filter, anything that
/// narrows a list that otherwise has items.
///
/// Not the same as [ProjectsEmptyState]: this one means "nothing matched",
/// not "you have nothing yet".
class ProjectsNoResults extends StatelessWidget {
  const ProjectsNoResults({
    super.key,
    required this.insets,
    required this.title,
    required this.message,
  });

  final Insets insets;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: insets.page),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const StateIllustration(name: 'no_results'),
              const SizedBox(height: UIConstants.md),
              Text(
                title,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: UIConstants.sm),
              Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.mutedForeground,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
