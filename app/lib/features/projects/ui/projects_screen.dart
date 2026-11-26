import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/errors/app_error_view.dart';
import 'package:studio_os/core/presentation/error_state.dart';
import 'package:studio_os/core/presentation/initials.dart';
import 'package:studio_os/core/presentation/responsive.dart';
import 'package:studio_os/core/presentation/window_size.dart';
import 'package:studio_os/features/auth/ui/profile/controllers/profile_controller.dart';
import 'package:studio_os/features/projects/data/models/project.dart';
import 'package:studio_os/features/projects/ui/controller/projects_controller.dart';
import 'package:studio_os/features/projects/ui/projects_header.dart';
import 'package:studio_os/features/projects/ui/widgets/projects_empty_state.dart';

/// Screens are one frame: header, divider, body. Every state — loading,
/// empty, list, error — swaps into the body slot, so the header never moves.
class ProjectsScreen extends HookConsumerWidget {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ShadTheme.of(context).colorScheme;

    // The one profile read: the header takes initials, and the empty-state
    // profile card will reuse the same value.
    final profile = ref.watch(profileProvider).value;
    final initials = profile == null ? '' : initialsOf(profile);

    // Single entry point for both create affordances: the header button and
    // the empty-state CTA.
    void createProject() {}

    return LayoutBuilder(
      builder: (context, constraints) {
        // Local width, not screen width: once the shell's rail/sidebar exists,
        // the space this screen gets is narrower than the window.
        final size = windowSizeFor(constraints.maxWidth);
        final insets = Insets.of(size);

        return Scaffold(
          backgroundColor: colors.background,
          body: SafeArea(
            // The shell's nav bar owns the bottom inset.
            bottom: false,
            child: Column(
              children: [
                ProjectsHeader(
                  size: size,
                  insets: insets,
                  initials: initials,
                  // This screen is the only chrome until the shell lands, at
                  // which point the logo moves into the rail/sidebar.
                  showLogo: true,
                  onCreate: createProject,
                ),
                Divider(height: 1, color: colors.border),
                Expanded(
                  child: CustomScrollView(
                    slivers: [_body(ref, size, insets, createProject)],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Every branch is a sliver, so all four states share one scroll view.
  Widget _body(
    WidgetRef ref,
    WindowSize size,
    Insets insets,
    VoidCallback onCreate,
  ) {
    return ref
        .watch(projectsProvider)
        .when(
          loading: () => _Skeleton(insets: insets),

          error: (error, _) => SliverFillRemaining(
            hasScrollBody: false,
            child: ErrorState(
              title: 'Couldn’t load your projects',
              message: AppErrorView.from(error).description,
              onRetry: () => ref.invalidate(projectsProvider),
            ),
          ),

          data: (projects) => projects.isEmpty
              ? SliverFillRemaining(
                  hasScrollBody: false,
                  child: ProjectsEmptyState(
                    insets: insets,
                    onCreate: onCreate,
                    // Upper third on phones: reads as a screen with a job, not
                    // a splash screen, and stays in thumb reach.
                    alignment: size == WindowSize.compact
                        ? const Alignment(0, -0.35)
                        : Alignment.center,
                  ),
                )
              : _Projects(projects: projects, size: size, insets: insets),
        );
  }
}

class _Projects extends StatelessWidget {
  const _Projects({
    required this.projects,
    required this.size,
    required this.insets,
  });

  final List<ProjectData> projects;
  final WindowSize size;
  final Insets insets;

  @override
  Widget build(BuildContext context) {
    final padding = EdgeInsets.fromLTRB(
      insets.page,
      insets.section,
      insets.page,
      // Clear the home indicator / gesture bar.
      insets.section + MediaQuery.paddingOf(context).bottom,
    );

    if (size == WindowSize.compact) {
      return SliverPadding(
        padding: padding,
        sliver: SliverList.separated(
          itemCount: projects.length,
          separatorBuilder: (_, _) => SizedBox(height: insets.stack),
          itemBuilder: (context, index) =>
              _ProjectCard(project: projects[index]),
        ),
      );
    }

    // Columns are the grid's job: `maxCrossAxisExtent` adds or drops a column
    // as the window grows or shrinks. We never compute "2 vs 4".
    return SliverPadding(
      padding: padding,
      sliver: SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 380,
          mainAxisExtent: 150,
          mainAxisSpacing: insets.stack,
          crossAxisSpacing: insets.stack,
        ),
        itemCount: projects.length,
        itemBuilder: (context, index) => _ProjectCard(project: projects[index]),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project});

  final ProjectData project;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;
    final summary = project.summary?.trim() ?? '';

    // Skeleton card: name and summary only. Status badge, relative time and
    // the owner-only menu come with the card design.
    return ShadCard(
      title: Text(project.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      description: Text(
        summary.isEmpty ? 'No summary yet' : summary,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall?.copyWith(
          color: colors.mutedForeground,
        ),
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.insets});

  final Insets insets;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        insets.page,
        insets.section,
        insets.page,
        insets.section,
      ),
      sliver: SliverList.separated(
        itemCount: 3,
        separatorBuilder: (_, _) => SizedBox(height: insets.stack),
        itemBuilder: (_, _) => Container(
          height: 96,
          decoration: BoxDecoration(
            color: colors.muted,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
