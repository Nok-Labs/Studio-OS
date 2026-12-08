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
import 'package:studio_os/core/theme/color_scheme.dart';
import 'package:studio_os/features/dashboard/ui/controller/my_tasks_controller.dart';
import 'package:studio_os/features/dashboard/ui/widgets/my_task_create_dialog.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_search_bar.dart';
import 'package:studio_os/features/projects/data/models/task.dart';
import 'package:studio_os/features/projects/ui/controller/projects_controller.dart';

/// The first screen after sign-in: work assigned to the signed-in user across
/// projects. Projects are reachable from the temporary drawer.
class MyTasksScreen extends HookConsumerWidget {
  const MyTasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ShadTheme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final size = windowSizeFor(width);
    final insets = Insets.of(size);

    final searchController = useTextEditingController();
    final searchFocus = useFocusNode();
    final scaffoldKey = useMemoized(() => GlobalKey<ScaffoldState>());
    final initialized = useRef(false);

    useEffect(() {
      void sync() => ref
          .read(myTaskQueryProvider.notifier)
          .setQuery(searchController.text);
      searchController.addListener(sync);
      return () => searchController.removeListener(sync);
    }, [searchController]);

    useEffect(() {
      if (!initialized.value) {
        initialized.value = true;
        ref
            .read(myTaskViewModeProvider.notifier)
            .set(
              size == WindowSize.compact
                  ? TaskViewMode.list
                  : TaskViewMode.board,
            );
      }
      return null;
    }, [size]);

    void openCreate() {
      final projects = ref.read(projectsProvider).value ?? const [];
      showShadDialog<void>(
        context: context,
        builder: (context) => MyTaskCreateDialog(projects: projects),
      );
    }

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: colors.background,
      drawer: const AppDrawer(current: AppDestination.myTasks),
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                AppHeader(
                  size: size,
                  insets: insets,
                  onMenu: () => scaffoldKey.currentState?.openDrawer(),
                  search: size == WindowSize.compact
                      ? null
                      : ProjectsSearchBar(
                          controller: searchController,
                          focusNode: searchFocus,
                          showShortcut: false,
                        ),
                ),
                Divider(height: 1, color: colors.border),
                if (size == WindowSize.compact)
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
                const MyTaskToolbar(),
                Expanded(
                  child: _Body(size: size, insets: insets),
                ),
              ],
            ),
            Positioned(
              right: insets.page,
              bottom: insets.section + MediaQuery.paddingOf(context).bottom,
              child: ShadButton(
                onPressed: openCreate,
                child: const Text('New task'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MyTaskToolbar extends ConsumerWidget {
  const MyTaskToolbar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insets = Insets.of(windowSizeFor(MediaQuery.sizeOf(context).width));
    final projectFilter = ref.watch(myTaskProjectFilterProvider);
    final status = ref.watch(myTaskStatusFilterProvider);
    final mode = ref.watch(myTaskViewModeProvider);
    final projects = ref.watch(projectsProvider).value ?? const [];

    return Padding(
      padding: EdgeInsets.fromLTRB(insets.page, insets.stack, insets.page, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _Chip(
              label: 'All projects',
              selected: projectFilter == null,
              onTap: () =>
                  ref.read(myTaskProjectFilterProvider.notifier).set(null),
            ),
            for (final project in projects.take(4)) ...[
              const SizedBox(width: UIConstants.xs),
              _Chip(
                label: project.name,
                selected: projectFilter == project.id,
                onTap: () => ref
                    .read(myTaskProjectFilterProvider.notifier)
                    .set(project.id),
              ),
            ],
            const SizedBox(width: UIConstants.md),
            for (final value in MyTaskStatus.values) ...[
              _Chip(
                label: _statusLabel(value),
                selected: status == value,
                onTap: () =>
                    ref.read(myTaskStatusFilterProvider.notifier).set(value),
              ),
              const SizedBox(width: UIConstants.xs),
            ],
            const SizedBox(width: UIConstants.sm),
            _Chip(
              label: mode == TaskViewMode.board ? 'Board' : 'List',
              selected: true,
              onTap: () => ref
                  .read(myTaskViewModeProvider.notifier)
                  .set(
                    mode == TaskViewMode.board
                        ? TaskViewMode.list
                        : TaskViewMode.board,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(MyTaskStatus status) => switch (status) {
    MyTaskStatus.all => 'All',
    MyTaskStatus.todo => 'To do',
    MyTaskStatus.inProgress => 'Doing',
    MyTaskStatus.done => 'Done',
  };
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: UIConstants.md,
            vertical: UIConstants.sm,
          ),
          decoration: BoxDecoration(
            color: selected ? colors.brandSurface : colors.muted,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: selected ? colors.primary : colors.mutedForeground,
            ),
          ),
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.size, required this.insets});

  final WindowSize size;
  final Insets insets;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myTasksViewProvider);
    final mode = ref.watch(myTaskViewModeProvider);

    return async.when(
      loading: () => _Skeleton(insets: insets),
      error: (error, _) => ErrorState(
        title: 'Couldn’t load your tasks',
        message: AppErrorView.from(error).description,
        onRetry: () => ref.invalidate(myTasksProvider),
      ),
      data: (view) {
        if (!view.hasAny) {
          return EmptyState(
            icon: LucideIcons.listTodo,
            title: 'No tasks assigned to you',
            message: 'Tasks assigned to you across projects will show up here.',
          );
        }
        if (view.tasks.isEmpty) {
          return EmptyState(
            icon: LucideIcons.search,
            title: 'Nothing matched',
            message: 'Try a different search or filter.',
          );
        }
        return mode == TaskViewMode.board
            ? _Board(view: view, insets: insets)
            : _GroupedList(view: view, insets: insets);
      },
    );
  }
}

class _GroupedList extends StatelessWidget {
  const _GroupedList({required this.view, required this.insets});

  final MyTasksView view;
  final Insets insets;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (final group in DueGroup.values) {
      final tasks = view.groups[group] ?? const <TaskData>[];
      if (tasks.isEmpty) continue;
      children.add(
        Padding(
          padding: EdgeInsets.only(
            top: children.isEmpty ? 0 : insets.section,
            bottom: UIConstants.sm,
          ),
          child: Text(
            _groupLabel(group),
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: group == DueGroup.overdue
                  ? ShadTheme.of(context).colorScheme.destructive
                  : ShadTheme.of(context).colorScheme.foreground,
            ),
          ),
        ),
      );
      for (final task in tasks) {
        children.addAll([
          _TaskRow(
            task: task,
            projectName: view.projectNames[task.projectId] ?? 'Project',
          ),
          const SizedBox(height: UIConstants.sm),
        ]);
      }
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(
        insets.page,
        insets.section,
        insets.page,
        insets.section + UIConstants.xxl,
      ),
      children: children,
    );
  }

  String _groupLabel(DueGroup group) => switch (group) {
    DueGroup.overdue => 'Overdue',
    DueGroup.today => 'Today',
    DueGroup.thisWeek => 'This week',
    DueGroup.later => 'Later',
    DueGroup.noDate => 'No date',
  };
}

class _Board extends StatelessWidget {
  const _Board({required this.view, required this.insets});

  final MyTasksView view;
  final Insets insets;

  @override
  Widget build(BuildContext context) {
    const columns = [
      ('todo', 'To do'),
      ('in_progress', 'Doing'),
      ('done', 'Done'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.fromLTRB(
        insets.page,
        insets.section,
        insets.page,
        insets.section + UIConstants.xxl,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (status, label) in columns) ...[
            SizedBox(
              width: 260,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(label, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: UIConstants.sm),
                  for (final task in view.tasks.where(
                    (t) => t.status == status,
                  )) ...[
                    _TaskRow(
                      task: task,
                      projectName:
                          view.projectNames[task.projectId] ?? 'Project',
                    ),
                    const SizedBox(height: UIConstants.sm),
                  ],
                ],
              ),
            ),
            const SizedBox(width: UIConstants.md),
          ],
        ],
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({required this.task, required this.projectName});

  final TaskData task;
  final String projectName;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return ShadCard(
      padding: const EdgeInsets.all(UIConstants.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            task.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: UIConstants.xs),
          Text(
            '$projectName · ${_dueLabel(task)}',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: colors.mutedForeground),
          ),
        ],
      ),
    );
  }

  String _dueLabel(TaskData task) {
    final due = task.dueDate;
    if (due == null) return 'no due date';
    return '${due.year}-${due.month.toString().padLeft(2, '0')}-${due.day.toString().padLeft(2, '0')}';
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.insets});

  final Insets insets;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
        insets.page,
        insets.section,
        insets.page,
        insets.section,
      ),
      children: const [
        ShadCard(child: SizedBox(height: 64)),
        SizedBox(height: UIConstants.sm),
        ShadCard(child: SizedBox(height: 64)),
        SizedBox(height: UIConstants.sm),
        ShadCard(child: SizedBox(height: 64)),
      ],
    );
  }
}
