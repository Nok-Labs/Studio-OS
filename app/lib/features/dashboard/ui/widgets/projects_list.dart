import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';
import 'package:studio_os/core/presentation/layout/window_size.dart';
import 'package:studio_os/features/projects/data/models/project.dart';
import 'package:studio_os/features/dashboard/ui/widgets/project_card.dart';

/// Projects split into Recents and Older.
class ProjectsList extends StatelessWidget {
  const ProjectsList({
    super.key,
    required this.recents,
    required this.older,
    required this.size,
    required this.insets,
    required this.onOpen,
  });

  final List<ProjectData> recents;
  final List<ProjectData> older;
  final WindowSize size;
  final Insets insets;
  final void Function(String projectId) onOpen;

  @override
  Widget build(BuildContext context) {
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
