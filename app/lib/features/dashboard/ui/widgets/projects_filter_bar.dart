import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';

enum ProjectFilter { all, draft, active, completed }

/// Narrows the visible projects by status.
///
/// Defaults to [ProjectFilter.all] so newly created drafts are visible.
class ProjectsFilterBar extends StatelessWidget {
  const ProjectsFilterBar({
    super.key,
    required this.insets,
    required this.value,
    required this.onChanged,
  });

  final Insets insets;
  final ProjectFilter value;
  final ValueChanged<ProjectFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(insets.page, insets.stack, insets.page, 0),
      child: Row(
        children: [
          for (final filter in ProjectFilter.values) ...[
            _FilterChip(
              label: switch (filter) {
                ProjectFilter.all => 'All',
                ProjectFilter.draft => 'Draft',
                ProjectFilter.active => 'Active',
                ProjectFilter.completed => 'Completed',
              },
              selected: value == filter,
              onTap: () => onChanged(filter),
            ),
            if (filter != ProjectFilter.values.last)
              const SizedBox(width: UIConstants.xs),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? colors.secondary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? colors.border : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: selected ? colors.foreground : colors.mutedForeground,
            fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
