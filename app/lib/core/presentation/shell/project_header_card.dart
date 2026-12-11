import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/widgets/project_avatar.dart';
import 'package:studio_os/features/projects/data/models/project.dart';
import 'package:studio_os/features/projects/ui/controllers/project_controller.dart';
import 'package:studio_os/features/projects/ui/controllers/recent_projects_controller.dart';

/// Project identity at the top of the project rail.
class ProjectHeaderCard extends HookConsumerWidget {
  const ProjectHeaderCard({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shad = ShadTheme.of(context);
    final popover = useMemoized(ShadPopoverController.new);
    useEffect(() => popover.dispose, [popover]);

    final project = ref.watch(projectControllerProvider(projectId)).value;
    final name = project == null || project.name.isEmpty
        ? 'Project'
        : project.name;
    final initial = name == 'Project' ? '?' : name[0].toUpperCase();

    return LayoutBuilder(
      builder: (context, constraints) {
        final tight = constraints.maxWidth < 160;
        final avatar = ProjectAvatar(
          seed: projectId,
          initial: initial,
          size: 32,
        );

        if (tight) return avatar;

        return ShadPopover(
          controller: popover,
          anchor: const ShadAnchorAuto(
            followerAnchor: Alignment.bottomRight,
            targetAnchor: Alignment.topRight,
            offset: Offset(0, 0),
          ),
          popover: (context) => Material(
            type: MaterialType.transparency,
            child: SizedBox(
              width: 220,
              child: _ProjectMenu(
                currentProjectId: projectId,
                onClose: popover.hide,
              ),
            ),
          ),
          child: Semantics(
            button: true,
            label: 'Project menu',
            child: InkWell(
              onTap: popover.toggle,
              borderRadius: BorderRadius.circular(8),
              hoverColor: shad.colorScheme.accent.withValues(alpha: 0.35),
              child: Row(
                children: [
                  ProjectAvatar(seed: projectId, initial: initial, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: shad.textTheme.h4.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: UIConstants.sm),
                  Icon(
                    LucideIcons.chevronsUpDown,
                    size: 14,
                    color: shad.colorScheme.mutedForeground,
                  ),
                  const SizedBox(width: UIConstants.lg),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProjectMenu extends ConsumerWidget {
  const _ProjectMenu({required this.currentProjectId, required this.onClose});

  final String currentProjectId;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shad = ShadTheme.of(context);
    final projects = ref.watch(recentProjectsControllerProvider);
    final items = projects.value ?? const <ProjectData>[];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final project in items.take(4))
          _projectMenuItem(
            context,
            leading: ProjectAvatar(
              seed: project.id,
              initial: project.name.isEmpty
                  ? '?'
                  : project.name[0].toUpperCase(),
              size: 24,
            ),
            label: project.name,
            selected: project.id == currentProjectId,
            onPressed: () {
              onClose();
              context.goNamed(
                'project-overview',
                pathParameters: {'projectId': project.id},
              );
            },
          ),
        if (projects.isLoading && items.isEmpty)
          Padding(
            padding: const EdgeInsets.all(UIConstants.sm),
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: shad.colorScheme.primary,
              ),
            ),
          ),
        if (projects.hasError && items.isEmpty)
          Padding(
            padding: const EdgeInsets.all(UIConstants.sm),
            child: Text(
              "Couldn't load projects",
              style: shad.textTheme.muted.copyWith(
                fontSize: 13,
                color: shad.colorScheme.destructive,
              ),
            ),
          ),
        const ShadSeparator.horizontal(
          margin: EdgeInsets.symmetric(vertical: 4),
        ),
        _projectMenuItem(
          context,
          leading: SizedBox(
            width: 24,
            height: 24,
            child: Icon(
              LucideIcons.house,
              size: 16,
              color: shad.colorScheme.mutedForeground,
            ),
          ),
          label: 'Go home',
          onPressed: () {
            onClose();
            context.goNamed('dashboard');
          },
        ),
      ],
    );
  }

  Widget _projectMenuItem(
    BuildContext context, {
    required Widget leading,
    required String label,
    required VoidCallback onPressed,
    bool selected = false,
  }) {
    final shad = ShadTheme.of(context);

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(6),
      hoverColor: shad.colorScheme.accent.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: shad.textTheme.small.copyWith(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected
                      ? shad.colorScheme.primary
                      : shad.colorScheme.foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
