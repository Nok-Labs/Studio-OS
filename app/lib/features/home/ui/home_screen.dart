import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/errors/app_error_view.dart';
import 'package:studio_os/core/presentation/feedback/state_illustration.dart';
import 'package:studio_os/core/presentation/feedback/state_view.dart';
import 'package:studio_os/core/presentation/shell/app_shell.dart';
import 'package:studio_os/features/auth/ui/profile/controllers/profile_controller.dart';
import 'package:studio_os/features/home/ui/controllers/home_controller.dart';
import 'package:studio_os/features/home/ui/widgets/home_header.dart';
import 'package:studio_os/features/home/ui/widgets/home_section.dart';
import 'package:studio_os/features/home/ui/widgets/new_project_dialog.dart';
import 'package:studio_os/features/home/ui/widgets/project_section.dart';
import 'package:studio_os/features/home/ui/widgets/task_list.dart';
import 'package:studio_os/features/projects/data/models/task.dart';

/// The post-login landing screen.
///
/// Home is triage, not a second Tasks screen: it shows a capped slice of
/// what needs attention, what is next, and which projects moved recently.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shad = ShadTheme.of(context);

    return AppShell(
      appBarActions: [
        IconButton(
          tooltip: 'New project',
          icon: const Icon(LucideIcons.plus),
          onPressed: () => showNewProjectDialog(context),
        ),
      ],
      child: ColoredBox(
        color: shad.colorScheme.background,
        child: const _HomeContent(),
      ),
    );
  }
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shad = ShadTheme.of(context);
    final compact =
        MediaQuery.sizeOf(context).width < UIConstants.shellBreakpoint;

    final profile = ref.watch(profileProvider);
    final home = ref.watch(homeControllerProvider);
    final snapshot = home.value;

    final needsTasks = snapshot?.needsAttention ?? const <TaskData>[];
    final inFlightTasks = snapshot?.inFlight ?? const <TaskData>[];
    final recentProjects = snapshot?.projects ?? const [];

    final allEmpty =
        !home.isLoading &&
        home.error == null &&
        needsTasks.isEmpty &&
        inFlightTasks.isEmpty &&
        recentProjects.isEmpty;

    final Widget body;
    if (home.error != null) {
      final view = AppErrorView.from(home.error!);
      body = StateView(
        icon: LucideIcons.alertCircle,
        title: view.title,
        message: view.description,
        onRetry: () => ref.invalidate(homeControllerProvider),
      );
    } else if (home.isLoading) {
      body = Center(
        child: SpinKitThreeBounce(size: 20, color: shad.colorScheme.primary),
      );
    } else if (allEmpty) {
      body = StateView(
        illustration: const StateIllustration(name: 'empty', size: 220),
        title: "You don't have any projects yet.",
        message:
            'A project is where tasks live. Create one to get started, or ask a teammate to add you to theirs.',
        ctaLabel: 'New project',
        onCta: () => showNewProjectDialog(context),
      );
    } else {
      body = SingleChildScrollView(
        padding: compact
            ? const EdgeInsets.fromLTRB(
                UIConstants.md,
                UIConstants.md,
                UIConstants.md,
                UIConstants.lg,
              )
            : const EdgeInsets.fromLTRB(
                UIConstants.xl,
                UIConstants.sm,
                UIConstants.xl,
                UIConstants.xl,
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (needsTasks.isNotEmpty)
              HomeSection(
                title: 'Needs attention',
                seeAllLabel: 'See all',
                onSeeAll: () => context.goNamed('tasks-overdue'),
                child: TaskList(
                  tasks: needsTasks,
                  attention: true,
                  onOpen: (task) => context.goNamed(
                    'project-tasks',
                    pathParameters: {'projectId': task.projectId},
                  ),
                ),
              ),
            if (inFlightTasks.isNotEmpty)
              HomeSection(
                title: 'In flight',
                seeAllLabel: 'See all',
                onSeeAll: () => context.goNamed('tasks'),
                child: TaskList(
                  tasks: inFlightTasks,
                  attention: false,
                  onOpen: (task) => context.goNamed(
                    'project-tasks',
                    pathParameters: {'projectId': task.projectId},
                  ),
                ),
              ),
            if (recentProjects.isNotEmpty)
              HomeSection(
                title: 'Projects',
                seeAllLabel: 'All projects',
                onSeeAll: () => context.goNamed('projects'),
                child: ProjectGrid(
                  projects: recentProjects,
                  onOpen: (project) => context.goNamed(
                    'project-overview',
                    pathParameters: {'projectId': project.id},
                  ),
                ),
              )
            else
              ProjectEmptyTile(
                onNewProject: () => showNewProjectDialog(context),
              ),
          ],
        ),
      );
    }

    return Column(
      children: [
        if (!compact)
          HomeHeader(
            profile: profile.value,
            onNewProject: () => showNewProjectDialog(context),
          ),
        Expanded(child: body),
      ],
    );
  }
}
