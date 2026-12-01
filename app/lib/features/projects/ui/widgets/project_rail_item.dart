import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';

/// A single icon + label row in the project rail.
class ProjectRailItem extends StatelessWidget {
  const ProjectRailItem({
    super.key,
    required this.icon,
    required this.label,
    required this.expanded,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool expanded;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;
    final radius = ShadTheme.of(context).radius;
    final foreground = selected ? colors.foreground : colors.mutedForeground;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: UIConstants.sm,
        vertical: 2,
      ),
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          hoverColor: colors.muted,
          mouseCursor: SystemMouseCursors.click,
          child: Container(
            height: 40,
            padding: EdgeInsets.symmetric(
              horizontal: expanded ? UIConstants.md : 0,
            ),
            decoration: BoxDecoration(
              color: selected ? colors.muted : Colors.transparent,
              borderRadius: radius,
            ),
            child: Row(
              mainAxisAlignment: expanded
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: foreground),
                if (expanded) ...[
                  const SizedBox(width: UIConstants.sm),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: foreground,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
