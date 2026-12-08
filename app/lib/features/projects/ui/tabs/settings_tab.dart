import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/errors/app_error_view.dart';
import 'package:studio_os/core/presentation/feedback/error_state.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';
import 'package:studio_os/core/presentation/layout/window_size.dart';
import 'package:studio_os/core/presentation/toast/toast_extensions.dart';
import 'package:studio_os/features/auth/ui/profile/controllers/profile_controller.dart';
import 'package:studio_os/features/projects/ui/controller/projects_controller.dart';

/// Project settings. Archive is owner-only, like delete and status changes.
class ProjectSettingsTab extends ConsumerWidget {
  const ProjectSettingsTab({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insets = Insets.of(windowSizeFor(MediaQuery.sizeOf(context).width));
    final projectsAsync = ref.watch(projectsProvider);
    if (projectsAsync.hasError) {
      return ErrorState(
        title: 'Couldn’t load this project',
        message: AppErrorView.from(projectsAsync.error!).description,
        onRetry: () => ref.invalidate(projectsProvider),
      );
    }
    final project = ProjectsController.fromList(projectsAsync.value, projectId);
    final profile = ref.watch(profileProvider).value;
    final isOwner =
        project != null && profile != null && project.ownerId == profile.id;

    if (project == null) {
      if (projectsAsync.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      return ErrorState(
        title: 'Project not found',
        message: 'This project may have been archived or deleted.',
        onRetry: () => ref.invalidate(projectsProvider),
      );
    }

    return ListView(
      padding: EdgeInsets.all(insets.page),
      children: [
        ShadCard(
          padding: const EdgeInsets.all(UIConstants.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                project.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: UIConstants.sm),
              Text(
                project.status,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: ShadTheme.of(context).colorScheme.mutedForeground,
                ),
              ),
            ],
          ),
        ),
        if (isOwner) ...[
          const SizedBox(height: UIConstants.lg),
          ShadButton.outline(
            onPressed: () async {
              try {
                await ref
                    .read(projectsProvider.notifier)
                    .archiveProject(project.id);
                if (context.mounted) context.goNamed('projects');
              } catch (error) {
                if (context.mounted) context.showFailureToast(error);
              }
            },
            child: const Text('Archive project'),
          ),
        ],
      ],
    );
  }
}
