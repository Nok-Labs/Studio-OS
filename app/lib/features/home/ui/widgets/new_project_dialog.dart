import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/errors/app_error_view.dart';
import 'package:studio_os/features/home/ui/controllers/home_controller.dart';

Future<void> showNewProjectDialog(BuildContext context) {
  return showShadDialog<void>(
    context: context,
    builder: (context) => const NewProjectDialog(),
  );
}

/// Minimal create flow: a name is the only required input. Everything else
/// (members, summary) can be set from the project once it exists.
class NewProjectDialog extends HookConsumerWidget {
  const NewProjectDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shad = ShadTheme.of(context);
    final formKey = useMemoized(() => GlobalKey<ShadFormState>());
    final name = useTextEditingController();
    final isSaving = useState(false);
    final error = useState<AppErrorView?>(null);

    Future<void> submit() async {
      if (!(formKey.currentState?.saveAndValidate() ?? false)) return;

      isSaving.value = true;
      error.value = null;

      final result = await ref
          .read(homeControllerProvider.notifier)
          .createProject(name.text.trim());
      if (!context.mounted) return;

      result.fold(
        ifLeft: (failure) {
          isSaving.value = false;
          error.value = AppErrorView.from(failure);
        },
        ifRight: (project) {
          final router = GoRouter.of(context);
          Navigator.of(context).pop();
          router.goNamed(
            'project-overview',
            pathParameters: {'projectId': project.id},
          );
        },
      );
    }

    return ShadDialog(
      title: const Text('New project'),
      description: const Text(
        'Name it now, you can add teammates once it exists.',
      ),
      constraints: const BoxConstraints(maxWidth: 440),
      actions: [
        ShadButton.outline(
          height: 36,
          onPressed: isSaving.value ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ShadButton(
          height: 36,
          enabled: !isSaving.value,
          onPressed: submit,
          child: isSaving.value
              ? SpinKitThreeBounce(size: 14, color: shad.colorScheme.primary)
              : const Text('Create'),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShadForm(
            key: formKey,
            child: ShadInputFormField(
              id: 'project-name',
              label: const Text('Project name'),
              controller: name,
              placeholder: const Text('e.g. Studio OS'),
              autofocus: true,
              enabled: !isSaving.value,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => submit(),
              validator: (value) {
                final trimmed = value.trim();
                if (trimmed.isEmpty) return 'Give the project a name';
                if (trimmed.length > 255) {
                  return 'Keep the name under 255 characters';
                }
                return null;
              },
            ),
          ),
          if (error.value != null) ...[
            const SizedBox(height: UIConstants.md),
            ShadAlert.destructive(
              title: Text(error.value!.title),
              description: error.value!.description == null
                  ? null
                  : Text(error.value!.description!),
            ),
          ],
        ],
      ),
    );
  }
}
