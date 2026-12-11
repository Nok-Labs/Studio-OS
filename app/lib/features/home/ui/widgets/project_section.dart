import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/features/home/ui/widgets/project_card.dart';
import 'package:studio_os/features/projects/data/models/project.dart';

/// Three recent projects, laid out responsively.
class ProjectGrid extends StatelessWidget {
  const ProjectGrid({super.key, required this.projects, required this.onOpen});

  final List<ProjectData> projects;
  final ValueChanged<ProjectData> onOpen;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: projects.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 360,
        mainAxisExtent: 280,
        crossAxisSpacing: UIConstants.md,
        mainAxisSpacing: UIConstants.md,
      ),
      itemBuilder: (context, index) => ProjectCard(
        project: projects[index],
        onTap: () => onOpen(projects[index]),
      ),
    );
  }
}

/// The zero-project state: one centered new-project tile.
class ProjectEmptyTile extends StatelessWidget {
  const ProjectEmptyTile({super.key, required this.onNewProject});

  final VoidCallback onNewProject;

  @override
  Widget build(BuildContext context) {
    final shad = ShadTheme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: ShadCard(
          padding: EdgeInsets.zero,
          radius: BorderRadius.circular(8),
          clipBehavior: Clip.antiAlias,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onNewProject,
              hoverColor: shad.colorScheme.accent.withValues(alpha: 0.45),
              child: Padding(
                padding: const EdgeInsets.all(UIConstants.lg),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: shad.colorScheme.accent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        LucideIcons.folderPlus,
                        size: UIConstants.iconMd,
                        color: shad.colorScheme.mutedForeground,
                      ),
                    ),
                    const SizedBox(height: UIConstants.md),
                    Text(
                      'New project',
                      style: shad.textTheme.large.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: UIConstants.xs),
                    Text(
                      'Create one to get started, or ask a teammate to add you to theirs.',
                      textAlign: TextAlign.center,
                      style: shad.textTheme.muted.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: UIConstants.md),
                    ShadButton(
                      size: ShadButtonSize.sm,
                      leading: const Icon(LucideIcons.plus, size: 16),
                      onPressed: onNewProject,
                      child: const Text('New project'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
