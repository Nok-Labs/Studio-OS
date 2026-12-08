import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';
import 'package:studio_os/features/dashboard/ui/controller/dashboard_controller.dart';

/// Narrows the visible projects by status and optionally hosts page-level actions.
///
/// Defaults to [ProjectFilter.all] so newly created active projects are visible.
class ProjectsFilterBar extends StatelessWidget {
  const ProjectsFilterBar({
    super.key,
    required this.insets,
    required this.value,
    required this.onChanged,
    this.onCreate,
    this.onArchived,
  });

  final Insets insets;
  final ProjectFilter value;
  final ValueChanged<ProjectFilter> onChanged;
  final VoidCallback? onCreate;
  final VoidCallback? onArchived;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(insets.page, insets.stack, insets.page, 0),
      child: Row(
        children: [
          for (final filter in ProjectFilter.values) ...[
            _chip(context, filter),
            if (filter != ProjectFilter.values.last)
              const SizedBox(width: UIConstants.xs),
          ],
          const Spacer(),
          if (onArchived != null)
            IconButton(
              tooltip: 'Archived projects',
              onPressed: onArchived,
              icon: const Icon(LucideIcons.archive, size: UIConstants.iconMd),
            ),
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

  Widget _chip(BuildContext context, ProjectFilter filter) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;
    final selected = value == filter;
    final foreground = selected ? colors.foreground : colors.mutedForeground;

    return InkWell(
      onTap: () => onChanged(filter),
      borderRadius: BorderRadius.circular(999),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      focusColor: Colors.transparent,
      mouseCursor: SystemMouseCursors.click,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? colors.muted : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? colors.border : Colors.transparent,
          ),
        ),
        child: Text(
          _labelFor(filter),
          style: theme.textTheme.labelMedium?.copyWith(
            color: foreground,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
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
