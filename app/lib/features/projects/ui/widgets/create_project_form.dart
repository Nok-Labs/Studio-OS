import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/toast/toast_extensions.dart';
import 'package:studio_os/features/projects/ui/controller/create_project_controller.dart';

/// New-project form, hosted by the create launcher dialog.
///
/// The form owns its fields; [CreateProjectController] owns submit state, and
/// the host closes itself through [onCreated].
class CreateProjectForm extends HookConsumerWidget {
  const CreateProjectForm({super.key, required this.onCreated});

  /// Called after a successful create; the launcher uses it to close.
  final void Function(BuildContext context) onCreated;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ShadTheme.of(context).colorScheme;
    final formKey = useMemoized(() => GlobalKey<ShadFormState>());
    final nameController = useTextEditingController();
    final summaryController = useTextEditingController();

    final isLoading = ref.watch(createProjectControllerProvider).isLoading;

    ref.listen<AsyncValue<void>>(createProjectControllerProvider, (
      previous,
      next,
    ) {
      next.whenOrNull(
        error: (error, _) => context.showFailureToast(error),
        data: (_) {
          if (previous?.isLoading != true) return;
          if (context.mounted) onCreated(context);
        },
      );
    });

    void onSubmit() {
      if (formKey.currentState?.saveAndValidate() ?? false) {
        ref
            .read(createProjectControllerProvider.notifier)
            .submit(name: nameController.text, summary: summaryController.text);
      }
    }

    return ShadForm(
      key: formKey,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ShadInputFormField(
              id: 'name',
              controller: nameController,
              placeholder: const Text('Name'),
              autofocus: true,
              enabled: !isLoading,
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  v.trim().isEmpty ? 'Project name is required' : null,
            ),
            const SizedBox(height: UIConstants.md),
            ShadTextarea(
              controller: summaryController,
              placeholder: const Text('Summary (optional)'),
              minHeight: 80,
              maxHeight: 120,
              enabled: !isLoading,
              onSubmitted: (_) => onSubmit(),
            ),
            const SizedBox(height: UIConstants.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ShadButton.ghost(
                  onPressed: isLoading
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: UIConstants.sm),
                ShadButton(
                  onPressed: isLoading ? null : onSubmit,
                  child: isLoading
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
      ),
    );
  }
}
