import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/chrome/app_header.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';
import 'package:studio_os/core/presentation/layout/window_size.dart';
import 'package:studio_os/features/projects/ui/controller/projects_controller.dart';

/// Index order matches the shell's branches.
const _destinations = [
  (icon: LucideIcons.layoutDashboard, label: 'Overview', route: 'project'),
  (icon: LucideIcons.squareCheck, label: 'Tasks', route: 'projectTasks'),
  (icon: LucideIcons.users, label: 'Team', route: 'projectTeam'),
  (icon: LucideIcons.settings, label: 'Settings', route: 'projectSettings'),
];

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
          _destinations[index].route,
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
                        _rail(
                          context,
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
              ? _bottomNav(
                  context,
                  selectedIndex: navigationShell.currentIndex,
                  onSelected: select,
                )
              : null,
        );
      },
    );
  }

  Widget _rail(
    BuildContext context, {
    required bool expanded,
    required VoidCallback onToggle,
    required int selectedIndex,
    required ValueChanged<int> onSelect,
    required String projectName,
  }) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    return Container(
      width: expanded
          ? UIConstants.projectRailWidth
          : UIConstants.projectRailCollapsedWidth,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(right: BorderSide(color: colors.border)),
      ),
      child: Column(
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
                if (expanded) ...[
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
          for (var i = 0; i < _destinations.length; i++)
            _railItem(
              context,
              icon: _destinations[i].icon,
              label: _destinations[i].label,
              expanded: expanded,
              selected: selectedIndex == i,
              onTap: () => onSelect(i),
            ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(UIConstants.sm),
            child: Align(
              alignment: expanded ? Alignment.centerLeft : Alignment.center,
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
      ),
    );
  }

  Widget _railItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool expanded,
    required bool selected,
    required VoidCallback onTap,
  }) {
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

  Widget _bottomNav(
    BuildContext context, {
    required int selectedIndex,
    required ValueChanged<int> onSelected,
  }) {
    final colors = ShadTheme.of(context).colorScheme;

    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelected,
      backgroundColor: colors.background,
      indicatorColor: colors.muted,
      surfaceTintColor: Colors.transparent,
      destinations: [
        for (final destination in _destinations)
          NavigationDestination(
            icon: Icon(destination.icon),
            label: destination.label,
          ),
      ],
    );
  }

  /// `/projects/<id>/...` — keeps the shell working even when the builder's
  /// state has no path params.
  String _projectIdFrom(BuildContext context) {
    final segments = GoRouterState.of(context).uri.pathSegments;
    return segments.length > 1 ? segments[1] : '';
  }
}
