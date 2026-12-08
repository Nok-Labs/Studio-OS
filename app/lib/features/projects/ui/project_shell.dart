import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/chrome/app_drawer.dart';
import 'package:studio_os/core/presentation/chrome/app_header.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';
import 'package:studio_os/core/presentation/layout/window_size.dart';
import 'package:studio_os/core/theme/color_scheme.dart';
import 'package:studio_os/features/projects/data/models/project.dart';
import 'package:studio_os/features/projects/ui/controller/projects_controller.dart';

/// Index order matches the shell's branches.
const _destinations = [
  (icon: LucideIcons.layoutDashboard, label: 'Overview', route: 'project'),
  (icon: LucideIcons.squareCheck, label: 'Tasks', route: 'projectTasks'),
  (icon: LucideIcons.users, label: 'Team', route: 'projectTeam'),
  (icon: LucideIcons.settings, label: 'Settings', route: 'projectSettings'),
];

/// Persistent chrome for one project: a full-height rail (medium+) and a header
/// that only spans the content column.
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
    final scaffoldKey = useMemoized(() => GlobalKey<ScaffoldState>());
    final switcher = useMemoized(() => ShadPopoverController());
    useEffect(() => switcher.dispose, [switcher]);

    final colors = ShadTheme.of(context).colorScheme;
    final effectiveProjectId = projectId.isNotEmpty
        ? projectId
        : _projectIdFrom(context);
    final projectsAsync = ref.watch(projectsProvider);
    final projects = projectsAsync.value;
    final projectsLoadFailed = projectsAsync.hasError;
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

        final content = Column(
          children: [
            AppHeader(
              size: size,
              insets: insets,
              onMenu: isCompact
                  ? () => scaffoldKey.currentState?.openDrawer()
                  : null,
            ),
            Divider(height: 1, color: colors.border),
            if (isCompact)
              _compactProjectNav(
                context,
                project: project,
                selectedIndex: navigationShell.currentIndex,
                onSelect: select,
                insets: insets,
              )
            else
              _desktopBreadcrumb(
                context,
                project: project,
                selectedIndex: navigationShell.currentIndex,
                insets: insets,
              ),
            Expanded(child: navigationShell),
          ],
        );

        return Scaffold(
          key: scaffoldKey,
          backgroundColor: colors.background,
          drawer: isCompact
              ? const AppDrawer(current: AppDestination.projects)
              : null,
          body: SafeArea(
            bottom: false,
            child: isCompact
                ? content
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _rail(
                        context,
                        expanded: expanded.value,
                        onToggle: () => expanded.value = !expanded.value,
                        selectedIndex: navigationShell.currentIndex,
                        onSelect: select,
                        project: project,
                        projects: projects ?? const [],
                        switcher: switcher,
                        loadFailed: projectsLoadFailed,
                        onRetry: () => ref.invalidate(projectsProvider),
                      ),
                      Expanded(child: content),
                    ],
                  ),
          ),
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
    required ProjectData? project,
    required List<ProjectData> projects,
    required ShadPopoverController switcher,
    required bool loadFailed,
    required VoidCallback onRetry,
  }) {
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
            child: expanded
                ? Row(
                    children: [
                      _railIcon(
                        tooltip: 'Back to dashboard',
                        icon: LucideIcons.arrowLeft,
                        onPressed: () => context.goNamed('dashboard'),
                      ),
                      const Spacer(),
                      _railIcon(
                        tooltip: 'Collapse',
                        icon: LucideIcons.panelLeftClose,
                        onPressed: onToggle,
                      ),
                    ],
                  )
                : Column(
                    children: [
                      _railIcon(
                        tooltip: 'Back to dashboard',
                        icon: LucideIcons.arrowLeft,
                        onPressed: () => context.goNamed('dashboard'),
                      ),
                      _railIcon(
                        tooltip: 'Expand',
                        icon: LucideIcons.panelLeftOpen,
                        onPressed: onToggle,
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: UIConstants.xs),
          _railItem(
            context,
            icon: LucideIcons.listTodo,
            label: 'My tasks',
            expanded: expanded,
            selected: false,
            onTap: () => context.goNamed('dashboard'),
          ),
          _railItem(
            context,
            icon: LucideIcons.folder,
            label: 'Projects',
            expanded: expanded,
            selected: false,
            onTap: () => context.goNamed('projects'),
          ),
          _railItem(
            context,
            icon: LucideIcons.settings,
            label: 'Settings',
            expanded: expanded,
            selected: false,
            onTap: () => context.goNamed('settings'),
          ),
          Divider(height: UIConstants.md, color: colors.border),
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
            child: _projectSwitcher(
              context,
              expanded: expanded,
              project: project,
              projects: projects,
              switcher: switcher,
              loadFailed: loadFailed,
              onRetry: onRetry,
            ),
          ),
        ],
      ),
    );
  }

  Widget _railIcon({
    required String tooltip,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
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
        child: Semantics(
          button: true,
          selected: selected,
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
      ),
    );
  }

  Widget _projectSwitcher(
    BuildContext context, {
    required bool expanded,
    required ProjectData? project,
    required List<ProjectData> projects,
    required ShadPopoverController switcher,
    required bool loadFailed,
    required VoidCallback onRetry,
  }) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;
    final radius = ShadTheme.of(context).radius;

    final card = InkWell(
      onTap: switcher.toggle,
      borderRadius: radius,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: colors.muted,
      mouseCursor: SystemMouseCursors.click,
      child: Container(
        height: expanded ? 56 : 44,
        padding: EdgeInsets.symmetric(
          horizontal: expanded ? UIConstants.sm : 0,
        ),
        decoration: BoxDecoration(
          color: colors.card,
          border: Border.all(color: colors.border),
          borderRadius: radius,
        ),
        child: expanded
            ? Row(
                children: [
                  Icon(
                    LucideIcons.folder,
                    size: 16,
                    color: colors.mutedForeground,
                  ),
                  const SizedBox(width: UIConstants.sm),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Project',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.mutedForeground,
                          ),
                        ),
                        Text(
                          loadFailed
                              ? 'Couldn’t load'
                              : project?.name ?? 'Loading…',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: loadFailed
                                ? colors.destructive
                                : colors.foreground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (loadFailed)
                    IconButton(
                      tooltip: 'Retry',
                      onPressed: onRetry,
                      icon: const Icon(LucideIcons.refreshCw, size: 14),
                    )
                  else
                    Icon(
                      LucideIcons.chevronsUpDown,
                      size: 14,
                      color: colors.mutedForeground,
                    ),
                ],
              )
            : Icon(LucideIcons.folder, size: 18, color: colors.foreground),
      ),
    );

    return ShadPopover(
      controller: switcher,
      padding: const EdgeInsets.all(4),
      anchor: const ShadAnchor(
        childAlignment: Alignment.bottomLeft,
        overlayAlignment: Alignment.topLeft,
        offset: Offset(0, -8),
      ),
      popover: (context) => Material(
        type: MaterialType.transparency,
        child: _projectMenu(context, projects, project, switcher),
      ),
      child: Tooltip(message: 'Switch project', child: card),
    );
  }

  Widget _projectMenu(
    BuildContext context,
    List<ProjectData> projects,
    ProjectData? current,
    ShadPopoverController switcher,
  ) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    if (projects.isEmpty) {
      return SizedBox(
        width: 240,
        child: Padding(
          padding: const EdgeInsets.all(UIConstants.md),
          child: Text(
            'No projects yet',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.mutedForeground,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: 240,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 320),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final project in projects)
                InkWell(
                  onTap: () {
                    switcher.hide();
                    if (project.id != current?.id) {
                      context.goNamed(
                        'project',
                        pathParameters: {'projectId': project.id},
                      );
                    }
                  },
                  borderRadius: BorderRadius.circular(UIConstants.sm - 2),
                  hoverColor: colors.accent,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: UIConstants.sm,
                      vertical: UIConstants.sm,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.folder,
                          size: 15,
                          color: colors.mutedForeground,
                        ),
                        const SizedBox(width: UIConstants.sm),
                        Expanded(
                          child: Text(
                            project.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.popoverForeground,
                            ),
                          ),
                        ),
                        if (project.id == current?.id)
                          Icon(
                            LucideIcons.check,
                            size: 15,
                            color: colors.primary,
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _desktopBreadcrumb(
    BuildContext context, {
    required ProjectData? project,
    required int selectedIndex,
    required Insets insets,
  }) {
    final colors = ShadTheme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        insets.page,
        insets.stack,
        insets.page,
        UIConstants.xs,
      ),
      child: Text(
        'Projects  ›  ${project?.name ?? 'Project'}  ›  ${_destinations[selectedIndex].label}',
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: colors.mutedForeground),
      ),
    );
  }

  Widget _compactProjectNav(
    BuildContext context, {
    required ProjectData? project,
    required int selectedIndex,
    required ValueChanged<int> onSelect,
    required Insets insets,
  }) {
    final colors = ShadTheme.of(context).colorScheme;
    final name = project?.name ?? 'Project';
    final current = _destinations[selectedIndex].label;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            insets.page,
            insets.stack,
            insets.page,
            UIConstants.xs,
          ),
          child: Text(
            'Projects  ›  $name  ›  $current',
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: colors.mutedForeground),
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: insets.page),
            itemCount: _destinations.length,
            separatorBuilder: (_, _) => const SizedBox(width: UIConstants.xs),
            itemBuilder: (context, index) {
              final selected = index == selectedIndex;
              return Semantics(
                button: true,
                selected: selected,
                child: InkWell(
                  onTap: () => onSelect(index),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(
                      horizontal: UIConstants.md,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? colors.brandSurface : colors.muted,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      _destinations[index].label,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: selected
                            ? colors.primary
                            : colors.mutedForeground,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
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
