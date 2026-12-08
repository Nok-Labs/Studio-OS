import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/errors/app_error_view.dart';
import 'package:studio_os/core/presentation/chrome/app_drawer.dart';
import 'package:studio_os/core/presentation/chrome/app_header.dart';
import 'package:studio_os/core/presentation/feedback/empty_state.dart';
import 'package:studio_os/core/presentation/feedback/error_state.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';
import 'package:studio_os/core/presentation/layout/window_size.dart';
import 'package:studio_os/core/presentation/toast/toast_extensions.dart';
import 'package:studio_os/features/projects/ui/controller/projects_controller.dart';

/// Owner-only list of archived projects. Members never see this screen.
class ArchivedProjectsScreen extends HookConsumerWidget {
  const ArchivedProjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ShadTheme.of(context).colorScheme;
    final size = windowSizeFor(MediaQuery.sizeOf(context).width);
    final insets = Insets.of(size);
    final async = ref.watch(archivedProjectsProvider);
    final scaffoldKey = useMemoized(() => GlobalKey<ScaffoldState>());

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: colors.background,
      drawer: const AppDrawer(current: AppDestination.projects),
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              size: size,
              insets: insets,
              onMenu: () => scaffoldKey.currentState?.openDrawer(),
            ),
            Divider(height: 1, color: colors.border),
            Expanded(
              child: async.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => ErrorState(
                  title: 'Couldn’t load archived projects',
                  message: AppErrorView.from(error).description,
                  onRetry: () => ref.invalidate(archivedProjectsProvider),
                ),
                data: (projects) {
                  if (projects.isEmpty) {
                    return const EmptyState(
                      icon: LucideIcons.archive,
                      title: 'No archived projects',
                      message: 'Archived projects will appear here.',
                    );
                  }
                  return ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      insets.page,
                      insets.section,
                      insets.page,
                      insets.section,
                    ),
                    itemCount: projects.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: UIConstants.sm),
                    itemBuilder: (context, index) {
                      final project = projects[index];
                      return ShadCard(
                        padding: const EdgeInsets.all(UIConstants.md),
                        child: Row(
                          children: [
                            Expanded(child: Text(project.name)),
                            ShadButton.outline(
                              size: ShadButtonSize.sm,
                              onPressed: () async {
                                try {
                                  await ref
                                      .read(projectsProvider.notifier)
                                      .restoreProject(project.id);
                                } catch (error) {
                                  if (context.mounted) {
                                    context.showFailureToast(error);
                                  }
                                }
                              },
                              child: const Text('Restore'),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
