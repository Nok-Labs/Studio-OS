import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/errors/app_error_view.dart';
import 'package:studio_os/core/presentation/feedback/empty_state.dart';
import 'package:studio_os/core/presentation/feedback/error_state.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';
import 'package:studio_os/core/presentation/layout/window_size.dart';
import 'package:studio_os/core/theme/color_scheme.dart';
import 'package:studio_os/features/dashboard/ui/controller/my_tasks_controller.dart';
import 'package:studio_os/features/dashboard/ui/widgets/my_task_create_dialog.dart';
import 'package:studio_os/features/projects/data/models/task.dart';
import 'package:studio_os/features/projects/ui/controller/project_tasks_controller.dart';
import 'package:studio_os/features/projects/ui/controller/projects_controller.dart';

/// Tasks for one project. The scope chip switches to the signed-in user's
/// cross-project work without leaving the project.
class ProjectTasksTab extends HookConsumerWidget {
  const ProjectTasksTab({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = windowSizeFor(MediaQuery.sizeOf(context).width);
    final insets = Insets.of(size);
    final searchController = useTextEditingController();
    final allMine = useState(false);
    final board = useState(size != WindowSize.compact);
    final selected = useState<TaskData?>(null);

    final async = allMine.value
        ? ref.watch(myTasksProvider)
        : ref.watch(projectTasksProvider(projectId));
    final query = searchController.text.trim().toLowerCase();

    void openCreate() {
      final projects = ref.read(projectsProvider).value ?? const [];
      showShadDialog<void>(
        context: context,
        builder: (context) => MyTaskCreateDialog(
          projects: projects,
          initialProjectId: projectId,
          onCreated: () => ref.invalidate(projectTasksProvider(projectId)),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            insets.page,
            insets.stack,
            insets.page,
            0,
          ),
          child: Row(
            children: [
              _Chip(
                label: allMine.value ? 'All my work' : 'This project',
                selected: true,
                onTap: () => allMine.value = !allMine.value,
              ),
              const SizedBox(width: UIConstants.xs),
              _Chip(
                label: board.value ? 'Board' : 'List',
                selected: false,
                onTap: () => board.value = !board.value,
              ),
              const SizedBox(width: UIConstants.sm),
              ShadButton.outline(
                size: ShadButtonSize.sm,
                onPressed: openCreate,
                child: const Text('New task'),
              ),
              const SizedBox(width: UIConstants.sm),
              Expanded(
                child: ShadInput(
                  controller: searchController,
                  placeholder: const Text('Search tasks'),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: async.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => ErrorState(
              title: 'Couldn’t load tasks',
              message: AppErrorView.from(error).description,
              onRetry: () => allMine.value
                  ? ref.invalidate(myTasksProvider)
                  : ref.invalidate(projectTasksProvider(projectId)),
            ),
            data: (tasks) {
              final filtered = query.isEmpty
                  ? tasks
                  : tasks
                        .where(
                          (task) => task.title.toLowerCase().contains(query),
                        )
                        .toList();
              if (filtered.isEmpty) {
                return EmptyState(
                  icon: LucideIcons.listTodo,
                  title: 'No tasks yet',
                  message: 'Tasks in this scope will show up here.',
                  action: ShadButton(
                    onPressed: openCreate,
                    child: const Text('New task'),
                  ),
                );
              }
              final content = board.value
                  ? _Board(
                      tasks: filtered,
                      insets: insets,
                      onSelect: (task) => selected.value = task,
                    )
                  : _List(
                      tasks: filtered,
                      insets: insets,
                      onSelect: (task) => selected.value = task,
                    );
              return LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 900) return content;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: content),
                      SizedBox(
                        width: 340,
                        child: _Detail(task: selected.value, insets: insets),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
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
    return InkWell(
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
    );
  }
}

class _List extends StatelessWidget {
  const _List({
    required this.tasks,
    required this.insets,
    required this.onSelect,
  });

  final List<TaskData> tasks;
  final Insets insets;
  final ValueChanged<TaskData> onSelect;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final groups = <DueGroup, List<TaskData>>{
      for (final group in DueGroup.values) group: <TaskData>[],
    };
    for (final task in tasks) {
      groups[dueGroupForTask(task, now)]!.add(task);
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(
        insets.page,
        insets.section,
        insets.page,
        insets.section,
      ),
      children: [
        for (final group in DueGroup.values)
          if ((groups[group] ?? const []).isNotEmpty) ...[
            Text(
              _groupLabel(group),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: group == DueGroup.overdue
                    ? ShadTheme.of(context).colorScheme.destructive
                    : ShadTheme.of(context).colorScheme.foreground,
              ),
            ),
            const SizedBox(height: UIConstants.sm),
            for (final task in groups[group]!) ...[
              _TaskCard(task: task, onTap: () => onSelect(task)),
              const SizedBox(height: UIConstants.sm),
            ],
            SizedBox(height: insets.section),
          ],
      ],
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
  const _Board({
    required this.tasks,
    required this.insets,
    required this.onSelect,
  });

  final List<TaskData> tasks;
  final Insets insets;
  final ValueChanged<TaskData> onSelect;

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
        insets.section,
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
                  for (final task in tasks.where(
                    (t) => t.status == status,
                  )) ...[
                    _TaskCard(task: task, onTap: () => onSelect(task)),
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

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onTap});

  final TaskData task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(UIConstants.sm),
      child: ShadCard(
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
              '${task.area} · ${task.assigneeId == null ? 'unassigned' : 'assigned'}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colors.mutedForeground),
            ),
          ],
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.task, required this.insets});

  final TaskData? task;
  final Insets insets;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final task = this.task;
    if (task == null) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          UIConstants.md,
          insets.section,
          insets.page,
          insets.section,
        ),
        child: Text(
          'Select a task to see its details.',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: colors.mutedForeground),
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(
        UIConstants.md,
        insets.section,
        insets.page,
        insets.section,
      ),
      child: ShadCard(
        padding: const EdgeInsets.all(UIConstants.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(task.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: UIConstants.sm),
            Text(
              'Status  ${task.status}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colors.mutedForeground),
            ),
            const SizedBox(height: UIConstants.xs),
            Text(
              'Area  ${task.area}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colors.mutedForeground),
            ),
            const SizedBox(height: UIConstants.xs),
            Text(
              'Due  ${task.dueDate?.toString() ?? 'none'}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colors.mutedForeground),
            ),
          ],
        ),
      ),
    );
  }
}
