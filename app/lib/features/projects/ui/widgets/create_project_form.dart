import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/toast/toast_extensions.dart';
import 'package:studio_os/features/projects/ui/controller/projects_controller.dart';

/// New-project form, hosted by the create launcher dialog.
///
/// The form owns its fields and submit state; the host owns how it's presented
/// and closes itself through [onCreated].
class CreateProjectForm extends HookConsumerWidget {
  const CreateProjectForm({super.key, required this.onCreated});

  /// Called after a successful create; the launcher uses it to close.
  final void Function(BuildContext context) onCreated;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ShadTheme.of(context).colorScheme;
    final nameController = useTextEditingController();
    final summaryController = useTextEditingController();
    final loading = useState(false);
    final nameValue = useValueListenable(nameController).text;

    final canSubmit = nameValue.trim().isNotEmpty && !loading.value;

    Future<void> submit() async {
      if (loading.value || nameController.text.trim().isEmpty) return;
      loading.value = true;
      try {
        final summary = summaryController.text.trim();
        await ref
            .read(projectsProvider.notifier)
            .createProject(
              name: nameController.text.trim(),
              summary: summary.isEmpty ? null : summary,
            );
        if (!context.mounted) return;
        onCreated(context);
      } catch (error) {
        if (!context.mounted) return;
        context.showFailureToast(error);
      } finally {
        if (context.mounted) loading.value = false;
      }
    }

    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShadInput(
            controller: nameController,
            placeholder: const Text('Name'),
            autofocus: true,
            enabled: !loading.value,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: UIConstants.md),
          ShadTextarea(
            controller: summaryController,
            placeholder: const Text('Summary (optional)'),
            minHeight: 80,
            maxHeight: 120,
            enabled: !loading.value,
            onSubmitted: (_) => submit(),
          ),
          const SizedBox(height: UIConstants.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ShadButton.ghost(
                onPressed: loading.value
                    ? null
                    : () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: UIConstants.sm),
              ShadButton(
                onPressed: canSubmit ? submit : null,
                child: loading.value
                    ? SpinKitThreeBounce(
                        size: 16,
                        color: colors.primaryForeground,
                      )
                    : const Text('Create project'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
