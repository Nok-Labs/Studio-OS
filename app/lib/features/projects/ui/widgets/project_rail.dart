import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/features/projects/ui/widgets/project_destination.dart';
import 'package:studio_os/features/projects/ui/widgets/project_rail_item.dart';

/// Collapsible left rail for the project workspace.
class ProjectRail extends StatelessWidget {
  const ProjectRail({
    super.key,
    required this.expanded,
    required this.onToggle,
    required this.selectedIndex,
    required this.onSelect,
    required this.projectName,
  });

  final bool expanded;
  final VoidCallback onToggle;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final String projectName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      width: expanded
          ? UIConstants.projectRailWidth
          : UIConstants.projectRailCollapsedWidth,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(right: BorderSide(color: colors.border)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showLabels = expanded && constraints.maxWidth >= 140;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  UIConstants.sm,
                  UIConstants.sm,
                  UIConstants.sm,
                  UIConstants.md,
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Back to dashboard',
                      onPressed: () => context.goNamed('dashboard'),
                      icon: const Icon(LucideIcons.arrowLeft, size: 18),
                    ),
                    if (showLabels) ...[
                      const SizedBox(width: UIConstants.xs),
                      Expanded(
                        child: Text(
                          projectName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.foreground,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: UIConstants.xs),
              for (var i = 0; i < projectDestinations.length; i++)
                ProjectRailItem(
                  icon: projectDestinations[i].icon,
                  label: projectDestinations[i].label,
                  expanded: showLabels,
                  selected: selectedIndex == i,
                  onTap: () => onSelect(i),
                ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(UIConstants.sm),
                child: Align(
                  alignment: showLabels
                      ? Alignment.centerLeft
                      : Alignment.center,
                  child: IconButton(
                    tooltip: expanded ? 'Collapse' : 'Expand',
                    onPressed: onToggle,
                    icon: Icon(
                      expanded
                          ? LucideIcons.panelLeftClose
                          : LucideIcons.panelLeftOpen,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
