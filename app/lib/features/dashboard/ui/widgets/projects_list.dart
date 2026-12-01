import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';
import 'package:studio_os/core/presentation/layout/window_size.dart';
import 'package:studio_os/features/projects/data/models/project.dart';
import 'package:studio_os/features/dashboard/ui/widgets/project_card.dart';

/// Projects split into Recents and Older.
///
/// Recents: updated in the last 7 days, most recent first, capped at 3.
/// If nothing qualifies by age, the 3 most recently updated projects are
/// promoted so the section never looks arbitrary-empty. Everything else is
/// Older.
class ProjectsList extends StatelessWidget {
  const ProjectsList({
    super.key,
    required this.projects,
    required this.size,
    required this.insets,
    required this.onOpen,
  });

  final List<ProjectData> projects;
  final WindowSize size;
  final Insets insets;
  final void Function(String projectId) onOpen;

  @override
  Widget build(BuildContext context) {
    final sorted = [...projects]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final cutoff = DateTime.now().subtract(const Duration(days: 7));

    var recents = sorted.where((p) => p.updatedAt.isAfter(cutoff)).toList();
    if (recents.isEmpty) {
      recents = sorted.take(3).toList();
    } else if (recents.length > 3) {
      recents = recents.take(3).toList();
    }

    final recentIds = recents.map((p) => p.id).toSet();
    final older = sorted.where((p) => !recentIds.contains(p.id)).toList();

    final bottom = insets.section + MediaQuery.paddingOf(context).bottom;

    return SliverMainAxisGroup(
      slivers: [
        if (recents.isNotEmpty) ...[
          _SectionHeader(label: 'Recents', insets: insets, top: insets.section),
          _ProjectGroup(
            projects: recents,
            size: size,
            insets: insets,
            onOpen: onOpen,
          ),
        ],
        if (older.isNotEmpty) ...[
          _SectionHeader(
            label: 'Older',
            insets: insets,
            top: recents.isEmpty ? insets.section : UIConstants.lg,
          ),
          _ProjectGroup(
            projects: older,
            size: size,
            insets: insets,
            bottom: bottom,
            onOpen: onOpen,
          ),
        ] else
          SliverPadding(padding: EdgeInsets.only(bottom: bottom)),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.label,
    required this.insets,
    required this.top,
  });

  final String label;
  final Insets insets;
  final double top;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        insets.page,
        top,
        insets.page,
        UIConstants.md,
      ),
      sliver: SliverToBoxAdapter(
        child: Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            color: colors.mutedForeground,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _ProjectGroup extends StatelessWidget {
  const _ProjectGroup({
    required this.projects,
    required this.size,
    required this.insets,
    required this.onOpen,
    this.bottom = 0,
  });

  final List<ProjectData> projects;
  final WindowSize size;
  final Insets insets;
  final void Function(String projectId) onOpen;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final padding = EdgeInsets.fromLTRB(insets.page, 0, insets.page, bottom);

    if (size == WindowSize.compact) {
      return SliverPadding(
        padding: padding,
        sliver: SliverList.separated(
          itemCount: projects.length,
          separatorBuilder: (_, _) => SizedBox(height: insets.stack),
          itemBuilder: (context, index) => ProjectCard(
            project: projects[index],
            onTap: () => onOpen(projects[index].id),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: padding,
      sliver: SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 380,
          mainAxisExtent: 208,
          mainAxisSpacing: insets.stack,
          crossAxisSpacing: insets.stack,
        ),
        itemCount: projects.length,
        itemBuilder: (context, index) => ProjectCard(
          project: projects[index],
          onTap: () => onOpen(projects[index].id),
        ),
      ),
    );
  }
}
