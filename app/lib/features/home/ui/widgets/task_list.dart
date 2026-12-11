import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/theme/color_scheme.dart';
import 'package:studio_os/features/home/utils/home_format.dart';
import 'package:studio_os/features/projects/data/models/task.dart';

/// A compact cross-project task list. Rows open the task's project board.
class TaskList extends StatelessWidget {
  const TaskList({
    super.key,
    required this.tasks,
    required this.attention,
    required this.onOpen,
  });

  final List<TaskData> tasks;
  final bool attention;
  final ValueChanged<TaskData> onOpen;

  @override
  Widget build(BuildContext context) {
    final shad = ShadTheme.of(context);

    return ShadCard(
      padding: EdgeInsets.zero,
      radius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            for (var i = 0; i < tasks.length; i++)
              _TaskRow(
                task: tasks[i],
                attention: attention,
                last: i == tasks.length - 1,
                lineColor: shad.colorScheme.border,
                onTap: () => onOpen(tasks[i]),
              ),
          ],
        ),
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.task,
    required this.attention,
    required this.last,
    required this.lineColor,
    required this.onTap,
  });

  final TaskData task;
  final bool attention;
  final bool last;
  final Color lineColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shad = ShadTheme.of(context);
    final now = DateTime.now();

    return InkWell(
      onTap: onTap,
      hoverColor: shad.colorScheme.accent.withValues(alpha: 0.45),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          border: last
              ? null
              : Border(bottom: BorderSide(color: lineColor, width: 0.7)),
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: attention
                    ? shad.colorScheme.destructive
                    : shad.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: shad.textTheme.small.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _areaLabel(task.area),
                    style: shad.textTheme.muted.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            if (task.dueDate != null) ...[
              const SizedBox(width: 12),
              _DueBadge(due: task.dueDate!, now: now),
            ],
          ],
        ),
      ),
    );
  }
}

class _DueBadge extends StatelessWidget {
  const _DueBadge({required this.due, required this.now});

  final DateTime due;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final shad = ShadTheme.of(context);
    final label = dueLabel(due, now);

    final (background, foreground) = switch (label) {
      'Overdue' => (
        shad.colorScheme.destructiveSurface,
        shad.colorScheme.destructive,
      ),
      'Due today' => (
        shad.colorScheme.warningSurface,
        shad.colorScheme.warning,
      ),
      _ => (shad.colorScheme.muted, shad.colorScheme.mutedForeground),
    };

    return ShadBadge(
      backgroundColor: background,
      foregroundColor: foreground,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.clock, size: 12, color: foreground),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: foreground)),
        ],
      ),
    );
  }
}

String _areaLabel(String area) {
  if (area.isEmpty) return 'Task';
  return area[0].toUpperCase() + area.substring(1);
}
