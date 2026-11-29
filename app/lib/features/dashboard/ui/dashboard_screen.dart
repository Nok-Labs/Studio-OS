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
import 'package:studio_os/core/providers/theme_provider.dart';
import 'package:studio_os/core/utils/initials.dart';
import 'package:studio_os/features/auth/controllers/session_controller.dart';
import 'package:studio_os/features/auth/ui/profile/controllers/profile_controller.dart';
import 'package:studio_os/features/dashboard/ui/widgets/dashboard_header.dart';
import 'package:studio_os/features/dashboard/ui/widgets/profile_prompt_card.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_empty_state.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_filter_bar.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_list.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_no_results.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_search_bar.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_skeleton.dart';
import 'package:studio_os/features/projects/ui/controller/projects_controller.dart';
import 'package:studio_os/features/projects/ui/widgets/create_project_launcher.dart';

/// Landing screen after sign-in: the projects overview.
///
/// One frame — header, divider, body — so loading, empty, list and error all
/// swap into the body and the chrome never moves between states.
class DashboardScreen extends HookConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ShadTheme.of(context).colorScheme;

    // The one profile read: the header takes initials, and the empty-state
    // profile card will reuse the same value.
    final profile = ref.watch(profileProvider).value;
    final initials = profile == null ? '' : initialsOf(profile);
    final name = profile == null ? 'Your account' : displayNameOf(profile);
    final themeMode = ref.watch(themeModeProvider);

    final searchController = useTextEditingController();
    final searchFocus = useFocusNode();
    final rawQuery = useValueListenable(searchController).text.trim();
    final query = rawQuery.toLowerCase();

    final filter = useState(ProjectFilter.all);

    final projects = ref.watch(projectsProvider).value;
    final hasProjects = projects != null && projects.isNotEmpty;
    final showChrome = hasProjects || query.isNotEmpty;

    // The prompt is only for a loaded profile with no display name: nothing to
    // nag about while the profile is loading or failed.
    final showProfilePrompt =
        profile != null && (profile.displayName?.trim().isEmpty ?? true);

    // Single entry point for both create affordances: the header button and
    // the empty-state CTA.
    void createProject() => openCreateProject(context);

    // Account menu. Settings carries the profile section.
    void openSettings() => context.push('/settings');

    Future<void> logOut() async {
      await ref.read(sessionProvider.notifier).logOut();
      if (context.mounted) context.goNamed('login');
    }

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
            // Local width, not screen width: once the shell's rail/sidebar
            // exists, the space this screen gets is narrower than the window.
            final size = windowSizeFor(constraints.maxWidth);
            final insets = Insets.of(size);

            return Scaffold(
              backgroundColor: colors.background,
              body: SafeArea(
                // The shell's nav bar owns the bottom inset.
                bottom: false,
                child: Column(
                  children: [
                    DashboardHeader(
                      size: size,
                      insets: insets,
                      initials: initials,
                      name: name,
                      email: profile?.email ?? '',
                      themeMode: themeMode,
                      onThemeModeChanged: (mode) => ref
                          .read(themeModeProvider.notifier)
                          .setThemeMode(mode),
                      // This screen is the only chrome until the shell lands,
                      // at which point the logo moves into the rail/sidebar.
                      showLogo: true,
                      onCreate: createProject,
                      onRefresh: () => ref.refresh(projectsProvider.future),
                      onSettings: openSettings,
                      onLogOut: logOut,
                      onHome: () => context.goNamed('dashboard'),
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
                      ),
                    Expanded(
                      child: size == WindowSize.compact
                          ? RefreshIndicator(
                              onRefresh: () =>
                                  ref.refresh(projectsProvider.future),
                              child: CustomScrollView(
                                slivers: [
                                  _body(
                                    ref,
                                    size,
                                    insets,
                                    createProject,
                                    query,
                                    rawQuery,
                                    filter.value,
                                    showProfilePrompt
                                        ? ProfilePromptCard(onTap: openSettings)
                                        : null,
                                  ),
                                ],
                              ),
                            )
                          : CustomScrollView(
                              slivers: [
                                _body(
                                  ref,
                                  size,
                                  insets,
                                  createProject,
                                  query,
                                  rawQuery,
                                  filter.value,
                                  showProfilePrompt
                                      ? ProfilePromptCard(onTap: openSettings)
                                      : null,
                                ),
                              ],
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

  /// Every branch is a sliver, so all four states share one scroll view.
  Widget _body(
    WidgetRef ref,
    WindowSize size,
    Insets insets,
    VoidCallback onCreate,
    String query,
    String rawQuery,
    ProjectFilter filter,
    Widget? profilePrompt,
  ) {
    return ref
        .watch(projectsProvider)
        .when(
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
                  // Upper third on phones: reads as a screen with a job, not
                  // a splash screen, and stays in thumb reach.
                  alignment: size == WindowSize.compact
                      ? const Alignment(0, -0.35)
                      : Alignment.center,
                ),
              );
            }

            final byStatus = switch (filter) {
              ProjectFilter.all => projects,
              ProjectFilter.draft =>
                projects
                    .where((p) => p.status.toLowerCase() == 'draft')
                    .toList(),
              ProjectFilter.active =>
                projects
                    .where((p) => p.status.toLowerCase() == 'active')
                    .toList(),
              ProjectFilter.completed =>
                projects
                    .where((p) => p.status.toLowerCase() == 'completed')
                    .toList(),
            };

            final filtered = query.isEmpty
                ? byStatus
                : byStatus
                      .where(
                        (p) =>
                            p.name.toLowerCase().contains(query) ||
                            (p.summary ?? '').toLowerCase().contains(query),
                      )
                      .toList();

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
                          ProjectFilter.completed =>
                            'No completed projects yet.',
                          ProjectFilter.all => 'No projects to show.',
                        },
                ),
              );
            }

            return ProjectsList(projects: filtered, size: size, insets: insets);
          },
        );
  }
}
