import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/errors/app_error_view.dart';
import 'package:studio_os/core/presentation/chrome/app_drawer.dart';
import 'package:studio_os/core/presentation/chrome/app_header.dart';
import 'package:studio_os/core/presentation/feedback/error_state.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';
import 'package:studio_os/core/presentation/layout/window_size.dart';
import 'package:studio_os/features/auth/ui/profile/controllers/profile_controller.dart';
import 'package:studio_os/features/dashboard/ui/controller/dashboard_controller.dart';
import 'package:studio_os/features/dashboard/ui/widgets/profile_prompt_card.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_empty_state.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_filter_bar.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_list.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_no_results.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_search_bar.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_skeleton.dart';
import 'package:studio_os/features/projects/ui/controller/projects_controller.dart';
import 'package:studio_os/features/projects/ui/widgets/create_project_launcher.dart';

/// Projects screen: the studio's live projects. The sign-in landing screen is
/// the My-tasks screen; projects are reached from the temporary drawer.
class DashboardScreen extends HookConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ShadTheme.of(context).colorScheme;
    final scaffoldKey = useMemoized(() => GlobalKey<ScaffoldState>());

    final searchController = useTextEditingController();
    final searchFocus = useFocusNode();
    useEffect(() {
      void sync() => ref
          .read(dashboardSearchQueryProvider.notifier)
          .setQuery(searchController.text);
      searchController.addListener(sync);
      return () => searchController.removeListener(sync);
    }, [searchController]);

    final filter = ref.watch(dashboardFilterProvider);
    final rawQuery = ref.watch(dashboardSearchQueryProvider).trim();
    final view = ref.watch(filteredProjectsProvider).value;
    final showChrome = (view?.hasAny ?? false) || rawQuery.isNotEmpty;
    final archived = ref.watch(archivedProjectsProvider).value ?? const [];
    final hasArchivedProjects = archived.isNotEmpty;

    void createProject() => openCreateProject(context);

    return CallbackShortcuts(
      bindings: {
        if (!kIsWeb) ...{
          const SingleActivator(LogicalKeyboardKey.keyF, control: true): () =>
              searchFocus.requestFocus(),
          const SingleActivator(LogicalKeyboardKey.keyF, meta: true): () =>
              searchFocus.requestFocus(),
        },
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = windowSizeFor(constraints.maxWidth);
            final insets = Insets.of(size);

            return Scaffold(
              key: scaffoldKey,
              backgroundColor: colors.background,
              drawer: const AppDrawer(current: AppDestination.projects),
              body: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    AppHeader(
                      size: size,
                      insets: insets,
                      onMenu: () => scaffoldKey.currentState?.openDrawer(),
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
                        value: filter,
                        onChanged: (v) => ref
                            .read(dashboardFilterProvider.notifier)
                            .setFilter(v),
                        onCreate: createProject,
                        onArchived: hasArchivedProjects
                            ? () => context.goNamed('archivedProjects')
                            : null,
                      ),
                    Expanded(child: _body(context, ref, size, insets)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    WidgetRef ref,
    WindowSize size,
    Insets insets,
  ) {
    final projectsAsync = ref.watch(filteredProjectsProvider);
    final filter = ref.watch(dashboardFilterProvider);
    final rawQuery = ref.watch(dashboardSearchQueryProvider).trim();
    final profile = ref.watch(profileProvider).value;
    final showProfilePrompt =
        profile != null && (profile.displayName?.trim().isEmpty ?? true);

    final scrollView = CustomScrollView(
      slivers: [
        projectsAsync.when(
          loading: () => ProjectsSkeleton(insets: insets),
          error: (error, _) => SliverFillRemaining(
            hasScrollBody: false,
            child: ErrorState(
              title: 'Couldn’t load your projects',
              message: AppErrorView.from(error).description,
              onRetry: () => ref.invalidate(projectsProvider),
            ),
          ),
          data: (view) {
            if (!view.hasAny) {
              return SliverFillRemaining(
                hasScrollBody: false,
                child: ProjectsEmptyState(
                  insets: insets,
                  onCreate: () => openCreateProject(context),
                  footer: showProfilePrompt
                      ? ProfilePromptCard(
                          onTap: () => context.goNamed('settings'),
                        )
                      : null,
                  alignment: size == WindowSize.compact
                      ? const Alignment(0, -0.35)
                      : Alignment.center,
                ),
              );
            }

            if (view.recents.isEmpty && view.older.isEmpty) {
              final filtering = rawQuery.isNotEmpty;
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
                          ProjectFilter.completed =>
                            'No completed projects yet.',
                          ProjectFilter.all => 'No projects to show.',
                        },
                ),
              );
            }

            return ProjectsList(
              recents: view.recents,
              older: view.older,
              size: size,
              insets: insets,
              onOpen: (projectId) => context.goNamed(
                'project',
                pathParameters: {'projectId': projectId},
              ),
            );
          },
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
}
