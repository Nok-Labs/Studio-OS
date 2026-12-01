import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/presentation/chrome/app_header.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';
import 'package:studio_os/core/presentation/layout/window_size.dart';
import 'package:studio_os/features/projects/ui/controller/projects_controller.dart';
import 'package:studio_os/features/projects/ui/widgets/project_bottom_nav.dart';
import 'package:studio_os/features/projects/ui/widgets/project_destination.dart';
import 'package:studio_os/features/projects/ui/widgets/project_rail.dart';

/// Persistent chrome for one project: header, collapsible rail (medium+), and
/// the branch navigator. Each tab owns its own page padding.
class ProjectShell extends HookConsumerWidget {
  const ProjectShell({
    super.key,
    required this.projectId,
    required this.navigationShell,
  });

  final String projectId;
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expanded = useState(true);
    final colors = ShadTheme.of(context).colorScheme;

    final effectiveProjectId = projectId.isNotEmpty
        ? projectId
        : _projectIdFrom(context);
    final projects = ref.watch(projectsProvider).value;
    final project = ProjectsController.fromList(projects, effectiveProjectId);

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = windowSizeFor(constraints.maxWidth);
        final insets = Insets.of(size);
        final isCompact = size == WindowSize.compact;

        // Navigate by name instead of `goBranch`: go_router asserts when a
        // branch's default route path contains parameters, which ours do
        // (`/projects/:projectId`). Flat tabs don't need per-branch stacks.
        void select(int index) => context.goNamed(
          projectDestinations[index].routeName,
          pathParameters: {'projectId': effectiveProjectId},
        );

        return Scaffold(
          backgroundColor: colors.background,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                AppHeader(size: size, insets: insets),
                Divider(height: 1, color: colors.border),
                Expanded(
                  child: Row(
                    children: [
                      if (!isCompact)
                        ProjectRail(
                          expanded: expanded.value,
                          onToggle: () => expanded.value = !expanded.value,
                          selectedIndex: navigationShell.currentIndex,
                          onSelect: select,
                          projectName: project?.name ?? '',
                        ),
                      Expanded(child: navigationShell),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: isCompact
              ? ProjectBottomNav(
                  selectedIndex: navigationShell.currentIndex,
                  onSelected: select,
                )
              : null,
        );
      },
    );
  }

  /// `/projects/<id>/...` — keeps the shell working even when the builder's
  /// state has no path params.
  String _projectIdFrom(BuildContext context) {
    final segments = GoRouterState.of(context).uri.pathSegments;
    return segments.length > 1 ? segments[1] : '';
  }
}
