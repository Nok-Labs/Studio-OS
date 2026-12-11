import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/widgets/project_avatar.dart';
import 'package:studio_os/core/presentation/widgets/user_avatar.dart';
import 'package:studio_os/features/projects/data/models/project.dart';

/// One project in the Home grid.
///
/// The grid owns the height; the card fills it and reports taps.
class ProjectCard extends StatelessWidget {
  const ProjectCard({super.key, required this.project, required this.onTap});

  final ProjectData project;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shad = ShadTheme.of(context);

    // Optional metadata lets the card stay rich without adding new columns.
    final meta = project.metadata ?? const <String, dynamic>{};
    final initial = project.name.isEmpty ? '?' : project.name[0].toUpperCase();
    final summary = project.summary?.trim() ?? '';
    final company = meta['company']?.toString();
    final phase = meta['phase']?.toString() ?? _statusLabel(project.status);
    final priority = meta['priority']?.toString();
    final dueDate = DateTime.tryParse(meta['due_date']?.toString() ?? '');
    final totalTasks = meta['task_total'] is num
        ? (meta['task_total'] as num).toInt()
        : null;
    final doneTasks = meta['task_done'] is num
        ? (meta['task_done'] as num).toInt()
        : null;
    final progress = totalTasks != null && totalTasks > 0 && doneTasks != null
        ? (doneTasks / totalTasks).clamp(0.0, 1.0)
        : null;
    final date = dueDate ?? project.lastActivityAt ?? project.updatedAt;
    final companyLabel = company == null ? phase : '$company • $phase';

    return ShadCard(
      padding: EdgeInsets.zero,
      radius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          hoverColor: shad.colorScheme.accent.withValues(alpha: 0.25),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ProjectAvatar(seed: project.id, initial: initial, size: 40),
                    const Spacer(),
                    _statusPill(context),
                  ],
                ),
                const SizedBox(height: UIConstants.md),
                Text(
                  project.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: shad.textTheme.large.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: UIConstants.xs),
                Text(
                  summary.isEmpty ? 'No summary yet' : summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: shad.textTheme.muted.copyWith(
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: UIConstants.md),
                _metaRow(
                  context,
                  icon: LucideIcons.building2,
                  label: companyLabel,
                ),
                const SizedBox(height: UIConstants.sm),
                Row(
                  children: [
                    Expanded(
                      child: _metaRow(
                        context,
                        icon: LucideIcons.flag,
                        label: DateFormat('MMM d, yyyy').format(date.toLocal()),
                      ),
                    ),
                    if (priority != null) ...[
                      const SizedBox(width: UIConstants.md),
                      Flexible(
                        child: _metaRow(
                          context,
                          icon: LucideIcons.signalHigh,
                          label: priority,
                        ),
                      ),
                    ],
                  ],
                ),
                // The grid fixes the card height; keep the footer at the bottom.
                const Spacer(),
                const ShadSeparator.horizontal(margin: EdgeInsets.zero),
                const SizedBox(height: UIConstants.md),
                Row(
                  children: [
                    if (progress != null) ...[
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 2,
                          backgroundColor: shad.colorScheme.muted,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${(progress * 100).round()}%',
                        style: shad.textTheme.muted.copyWith(fontSize: 12),
                      ),
                      const SizedBox(width: UIConstants.md),
                    ],
                    Icon(
                      LucideIcons.listChecks,
                      size: 14,
                      color: shad.colorScheme.mutedForeground,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      totalTasks != null
                          ? '${doneTasks ?? 0} / $totalTasks Tasks'
                          : '${project.openTaskCount} open',
                      style: shad.textTheme.muted.copyWith(fontSize: 12),
                    ),
                    const Spacer(),
                    _memberAvatars(context),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusPill(BuildContext context) {
    final shad = ShadTheme.of(context);
    final color = project.status.toLowerCase() == 'active'
        ? shad.colorScheme.primary
        : shad.colorScheme.mutedForeground;

    return ShadBadge.secondary(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(_statusLabel(project.status)),
        ],
      ),
    );
  }

  Widget _metaRow(
    BuildContext context, {
    required IconData icon,
    required String label,
  }) {
    final shad = ShadTheme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: shad.colorScheme.mutedForeground),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: shad.textTheme.muted.copyWith(fontSize: 12),
          ),
        ),
      ],
    );
  }

  /// Owner avatar, plus an overlapping +N bubble when the project has a team.
  Widget _memberAvatars(BuildContext context) {
    final shad = ShadTheme.of(context);
    final extra = project.memberCount > 1 ? project.memberCount - 1 : 0;

    return Semantics(
      label:
          '${project.memberCount} project '
          'member${project.memberCount == 1 ? '' : 's'}',
      excludeSemantics: true,
      child: SizedBox(
        width: extra > 0 ? 44 : 28,
        height: 28,
        child: Stack(
          children: [
            UserAvatar(seed: project.ownerId, initial: '?', size: 28),
            if (extra > 0)
              Positioned(
                left: 16,
                child: Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: shad.colorScheme.muted,
                    shape: BoxShape.circle,
                    border: Border.all(color: shad.colorScheme.card, width: 2),
                  ),
                  child: Text(
                    '+$extra',
                    style: shad.textTheme.small.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: shad.colorScheme.mutedForeground,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String _statusLabel(String status) {
  final label = status.replaceAll('_', ' ').trim();
  if (label.isEmpty) return 'Active';
  return label[0].toUpperCase() + label.substring(1);
}
