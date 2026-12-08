import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/toast/toast_extensions.dart';
import 'package:studio_os/features/dashboard/ui/controller/my_tasks_controller.dart';
import 'package:studio_os/features/projects/data/models/project.dart';

/// Creates a task directly from the front door. A project is required because
/// tasks always belong to one project on the server.
class MyTaskCreateDialog extends HookConsumerWidget {
  const MyTaskCreateDialog({
    super.key,
    required this.projects,
    this.initialProjectId,
    this.onCreated,
  });

  final List<ProjectData> projects;
  final String? initialProjectId;
  final VoidCallback? onCreated;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formKey = useMemoized(() => GlobalKey<ShadFormState>());
    final titleController = useTextEditingController();
    final projectId = useState<String?>(
      initialProjectId ?? (projects.isEmpty ? null : projects.first.id),
    );
    final isLoading = useState(false);

    Future<void> submit() async {
      if (!(formKey.currentState?.saveAndValidate() ?? false)) return;
      final selected = projectId.value;
      if (selected == null) return;
      isLoading.value = true;
      try {
        await ref
            .read(myTasksProvider.notifier)
            .createTask(projectId: selected, title: titleController.text);
        onCreated?.call();
        if (context.mounted) Navigator.of(context).pop();
      } catch (error) {
        if (context.mounted) context.showFailureToast(error);
      } finally {
        isLoading.value = false;
      }
    }

    return ShadForm(
      key: formKey,
      child: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ShadInputFormField(
              id: 'title',
              controller: titleController,
              placeholder: const Text('Task title'),
              autofocus: true,
              enabled: !isLoading.value,
              validator: (v) =>
                  v.trim().isEmpty ? 'Task title is required' : null,
            ),
            const SizedBox(height: UIConstants.md),
            if (projects.isEmpty)
              const Text('Add a project before creating a task.')
            else
              ShadSelect<String>(
                initialValue: selectedProject(projects, projectId.value),
                onChanged: (value) {
                  if (value != null) projectId.value = value;
                },
                placeholder: const Text('Project'),
                options: [
                  for (final project in projects)
                    ShadOption(value: project.id, child: Text(project.name)),
                ],
                selectedOptionBuilder: (context, value) => Text(
                  projects
                          .where((project) => project.id == value)
                          .map((project) => project.name)
                          .firstOrNull ??
                      'Project',
                ),
              ),
            const SizedBox(height: UIConstants.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ShadButton.ghost(
                  onPressed: isLoading.value
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: UIConstants.sm),
                ShadButton(
                  onPressed: isLoading.value ? null : submit,
                  child: const Text('Create task'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String selectedProject(List<ProjectData> projects, String? id) =>
      projects.where((p) => p.id == id).map((p) => p.name).firstOrNull ??
      (projects.isEmpty ? '' : projects.first.name);
}
