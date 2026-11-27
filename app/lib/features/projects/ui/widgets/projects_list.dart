import 'package:flutter/material.dart';
import 'package:studio_os/core/presentation/responsive.dart';
import 'package:studio_os/core/presentation/window_size.dart';
import 'package:studio_os/features/projects/data/models/project.dart';
import 'package:studio_os/features/projects/ui/widgets/project_card.dart';

/// Projects as slivers: one column on phones, an auto-column grid above.
///
/// Columns are the grid's job — `maxCrossAxisExtent` adds or drops one as the
/// window grows, so no breakpoint decides "2 versus 4".
class ProjectsList extends StatelessWidget {
  const ProjectsList({
    super.key,
    required this.projects,
    required this.size,
    required this.insets,
  });

  final List<ProjectData> projects;
  final WindowSize size;
  final Insets insets;

  @override
  Widget build(BuildContext context) {
    final padding = EdgeInsets.fromLTRB(
      insets.page,
      insets.section,
      insets.page,
      // Clear the home indicator / gesture bar.
      insets.section + MediaQuery.paddingOf(context).bottom,
    );

    if (size == WindowSize.compact) {
      return SliverPadding(
        padding: padding,
        sliver: SliverList.separated(
          itemCount: projects.length,
          separatorBuilder: (_, _) => SizedBox(height: insets.stack),
          itemBuilder: (context, index) =>
              ProjectCard(project: projects[index]),
        ),
      );
    }

    return SliverPadding(
      padding: padding,
      sliver: SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 380,
          mainAxisExtent: 168,
          mainAxisSpacing: insets.stack,
          crossAxisSpacing: insets.stack,
        ),
        itemCount: projects.length,
        itemBuilder: (context, index) => ProjectCard(project: projects[index]),
      ),
    );
  }
}
