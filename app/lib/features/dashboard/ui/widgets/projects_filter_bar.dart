import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';
import 'package:studio_os/features/dashboard/ui/controller/dashboard_controller.dart';

/// Narrows the visible projects by status and optionally hosts page-level actions.
///
/// Defaults to [ProjectFilter.all] so newly created drafts are visible.
class ProjectsFilterBar extends StatelessWidget {
  const ProjectsFilterBar({
    super.key,
    required this.insets,
    required this.value,
    required this.onChanged,
    this.onCreate,
  });

  final Insets insets;
  final ProjectFilter value;
  final ValueChanged<ProjectFilter> onChanged;
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(insets.page, insets.stack, insets.page, 0),
      child: Row(
        children: [
          for (final filter in ProjectFilter.values) ...[
            if (value == filter)
              ShadButton.outline(
                onPressed: () => onChanged(filter),
                size: ShadButtonSize.sm,
                height: 30,
                backgroundColor: colors.muted,
                hoverBackgroundColor: colors.muted,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(_labelFor(filter)),
              )
            else
              ShadButton.ghost(
                onPressed: () => onChanged(filter),
                size: ShadButtonSize.sm,
                height: 30,
                foregroundColor: colors.mutedForeground,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(_labelFor(filter)),
              ),
            if (filter != ProjectFilter.values.last)
              const SizedBox(width: UIConstants.xs),
          ],
          const Spacer(),
          if (onCreate != null)
            ShadButton.outline(
              onPressed: onCreate,
              size: ShadButtonSize.sm,
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              leading: const Icon(LucideIcons.plus, size: 14),
              child: const Text('Create project'),
            ),
        ],
      ),
    );
  }

  String _labelFor(ProjectFilter filter) => switch (filter) {
    ProjectFilter.all => 'All',
    ProjectFilter.draft => 'Draft',
    ProjectFilter.active => 'Active',
    ProjectFilter.completed => 'Completed',
  };
}
