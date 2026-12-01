import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/errors/app_error_view.dart';
import 'package:studio_os/core/presentation/feedback/error_state.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';
import 'package:studio_os/core/presentation/layout/window_size.dart';
import 'package:studio_os/features/auth/ui/profile/controllers/profile_controller.dart';
import 'package:studio_os/core/presentation/chrome/app_header.dart';
import 'package:studio_os/features/dashboard/ui/widgets/profile_prompt_card.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_empty_state.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_filter_bar.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_list.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_no_results.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_search_bar.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_skeleton.dart';
import 'package:studio_os/features/projects/data/models/project.dart';
import 'package:studio_os/features/projects/ui/controller/projects_controller.dart';
import 'package:studio_os/features/projects/ui/widgets/create_project_launcher.dart';

/// Landing screen after sign-in: the projects overview.
class DashboardScreen extends HookConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ShadTheme.of(context).colorScheme;

    final profile = ref.watch(profileProvider).value;
    final showProfilePrompt =
        profile != null && (profile.displayName?.trim().isEmpty ?? true);

    final searchController = useTextEditingController();
    final searchFocus = useFocusNode();
    final rawQuery = useValueListenable(searchController).text.trim();
    final query = rawQuery.toLowerCase();

    final filter = useState(ProjectFilter.all);

    final projectsAsync = ref.watch(projectsProvider);
    final projects = projectsAsync.value;
    final hasProjects = projects != null && projects.isNotEmpty;
    final showChrome = hasProjects || query.isNotEmpty;

    void createProject() => openCreateProject(context);
    void openProject(String projectId) =>
        context.goNamed('project', pathParameters: {'projectId': projectId});

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): () =>
            searchFocus.requestFocus(),
        const SingleActivator(LogicalKeyboardKey.keyF, meta: true): () =>
            searchFocus.requestFocus(),
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = windowSizeFor(constraints.maxWidth);
            final insets = Insets.of(size);

            return Scaffold(
              backgroundColor: colors.background,
              body: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    AppHeader(
                      size: size,
                      insets: insets,
                      search: showChrome && size != WindowSize.compact
                          ? ProjectsSearchBar(
                              controller: searchController,
                              focusNode: searchFocus,
                              showShortcut: !kIsWeb,
                            )
                          : null,
                    ),
                    Divider(height: 1, color: colors.border),
                    if (showChrome && size == WindowSize.compact)
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          insets.page,
                          insets.stack,
                          insets.page,
                          0,
                        ),
                        child: ProjectsSearchBar(
                          controller: searchController,
                          focusNode: searchFocus,
                          showShortcut: false,
                        ),
                      ),
                    if (showChrome)
                      ProjectsFilterBar(
                        insets: insets,
                        value: filter.value,
                        onChanged: (v) => filter.value = v,
                        onCreate: createProject,
                      ),

                    Expanded(
                      child: _buildScrollView(
                        context,
                        ref,
                        size: size,
                        insets: insets,
                        projectsAsync: projectsAsync,
                        onCreate: createProject,
                        onOpen: openProject,
                        query: query,
                        rawQuery: rawQuery,
                        filter: filter.value,
                        profilePrompt: showProfilePrompt
                            ? ProfilePromptCard(
                                onTap: () => context.goNamed('settings'),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildScrollView(
    BuildContext context,
    WidgetRef ref, {
    required WindowSize size,
    required Insets insets,
    required AsyncValue<List<ProjectData>> projectsAsync,
    required VoidCallback onCreate,
    required void Function(String projectId) onOpen,
    required String query,
    required String rawQuery,
    required ProjectFilter filter,
    required Widget? profilePrompt,
  }) {
    final scrollView = CustomScrollView(
      slivers: [
        _body(
          ref,
          projectsAsync,
          size,
          insets,
          onCreate,
          onOpen,
          query,
          rawQuery,
          filter,
          profilePrompt,
        ),
      ],
    );

    if (size == WindowSize.compact) {
      return RefreshIndicator(
        onRefresh: () => ref.refresh(projectsProvider.future),
        child: scrollView,
      );
    }
    return scrollView;
  }

  Widget _body(
    WidgetRef ref,
    AsyncValue<List<ProjectData>> projectsAsync,
    WindowSize size,
    Insets insets,
    VoidCallback onCreate,
    void Function(String projectId) onOpen,
    String query,
    String rawQuery,
    ProjectFilter filter,
    Widget? profilePrompt,
  ) {
    return projectsAsync.when(
      loading: () => ProjectsSkeleton(insets: insets),
      error: (error, _) => SliverFillRemaining(
        hasScrollBody: false,
        child: ErrorState(
          title: 'Couldn’t load your projects',
          message: AppErrorView.from(error).description,
          onRetry: () => ref.invalidate(projectsProvider),
        ),
      ),
      data: (projects) {
        if (projects.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: ProjectsEmptyState(
              insets: insets,
              onCreate: onCreate,
              footer: profilePrompt,
              alignment: size == WindowSize.compact
                  ? const Alignment(0, -0.35)
                  : Alignment.center,
            ),
          );
        }

        final filtered = _filterProjects(projects, filter, query);

        if (filtered.isEmpty) {
          final filtering = query.isNotEmpty;
          return SliverFillRemaining(
            hasScrollBody: false,
            child: ProjectsNoResults(
              insets: insets,
              title: filtering ? 'No projects found' : 'No projects here',
              message: filtering
                  ? 'Nothing matches "$rawQuery". Try a different name or filter.'
                  : switch (filter) {
                      ProjectFilter.draft => 'No draft projects yet.',
                      ProjectFilter.active => 'No active projects yet.',
                      ProjectFilter.completed => 'No completed projects yet.',
                      ProjectFilter.all => 'No projects to show.',
                    },
            ),
          );
        }

        return ProjectsList(
          projects: filtered,
          size: size,
          insets: insets,
          onOpen: onOpen,
        );
      },
    );
  }

  List<ProjectData> _filterProjects(
    List<ProjectData> projects,
    ProjectFilter filter,
    String query,
  ) {
    final byStatus = switch (filter) {
      ProjectFilter.all => projects,
      ProjectFilter.draft => projects.where(
        (p) => p.status.toLowerCase() == 'draft',
      ),
      ProjectFilter.active => projects.where(
        (p) => p.status.toLowerCase() == 'active',
      ),
      ProjectFilter.completed => projects.where(
        (p) => p.status.toLowerCase() == 'completed',
      ),
    };

    if (query.isEmpty) return byStatus.toList();

    return byStatus
        .where(
          (p) =>
              p.name.toLowerCase().contains(query) ||
              (p.summary ?? '').toLowerCase().contains(query),
        )
        .toList();
  }
}
