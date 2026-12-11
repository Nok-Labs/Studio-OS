import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/shell/nav_model.dart';
import 'package:studio_os/core/presentation/shell/nav_rail.dart';
import 'package:studio_os/core/presentation/shell/project_header_card.dart';

/// Adapts the rail to the viewport: a persistent rail on desktop, a drawer on
/// mobile. The route decides which rail the screen gets.
class AppShell extends HookWidget {
  const AppShell({
    super.key,
    required this.child,
    this.appBarActions = const [],
  });

  final Widget child;
  final List<Widget> appBarActions;

  @override
  Widget build(BuildContext context) {
    final route = GoRouterState.of(context);
    assert(
      route.name != null,
      'Every route must have a name so the rail can highlight it.',
    );
    final projectId = route.pathParameters['projectId'];
    final sections = projectId == null
        ? globalSections()
        : projectSections(projectId);
    final header = projectId == null
        ? const RailBrand()
        : ProjectHeaderCard(projectId: projectId);
    final activeName = route.name;
    final isWide =
        MediaQuery.sizeOf(context).width >= UIConstants.shellBreakpoint;

    if (!isWide) {
      return Scaffold(
        appBar: AppBar(actions: appBarActions),
        drawer: Drawer(
          width: kRailExpandedWidth,
          child: NavRail(
            sections: sections,
            header: header,
            activeName: activeName,
            onNavigate: () => Navigator.of(context).pop(),
          ),
        ),
        body: child,
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NavRail(sections: sections, header: header, activeName: activeName),
        Expanded(child: child),
      ],
    );
  }
}

List<NavSection> globalSections() => const [
  NavSection(
    entries: [
      NavLink(label: 'Home', routeName: 'dashboard', icon: LucideIcons.house),
    ],
  ),
  NavSection(
    label: 'TASKS',
    entries: [
      NavLink(
        label: 'My tasks',
        routeName: 'tasks',
        icon: LucideIcons.listTodo,
      ),
      NavLink(
        label: 'Overdue',
        routeName: 'tasks-overdue',
        icon: LucideIcons.clock,
      ),
    ],
  ),
  NavSection(
    label: 'PROJECTS',
    entries: [
      NavLink(
        label: 'All projects',
        routeName: 'projects',
        icon: LucideIcons.folder,
      ),
      NavLink(
        label: 'Archived',
        routeName: 'projects-archived',
        icon: LucideIcons.archive,
      ),
    ],
  ),
];

List<NavSection> projectSections(String id) {
  final pathParameters = {'projectId': id};

  return [
    NavSection(
      entries: [
        NavLink(
          label: 'Overview',
          routeName: 'project-overview',
          icon: LucideIcons.layoutDashboard,
          pathParameters: pathParameters,
        ),
      ],
    ),
    NavSection(
      label: 'TASKS',
      entries: [
        NavLink(
          label: 'All tasks',
          routeName: 'project-tasks',
          icon: LucideIcons.listTodo,
          pathParameters: pathParameters,
        ),
        NavLink(
          label: 'Assigned to me',
          routeName: 'project-tasks-assigned',
          icon: LucideIcons.user,
          pathParameters: pathParameters,
        ),
      ],
    ),
    NavSection(
      entries: [
        NavLink(
          label: 'Team',
          routeName: 'project-team',
          icon: LucideIcons.users,
          pathParameters: pathParameters,
        ),
      ],
    ),
  ];
}
