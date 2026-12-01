import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/toast/toast_extensions.dart';
import 'package:studio_os/features/settings/ui/controllers/set_display_name_controller.dart';

/// Modal dialog card to set or edit first and last name.
class SetDisplayNameDialog extends HookConsumerWidget {
  const SetDisplayNameDialog({
    super.key,
    this.initialFirstName,
    this.initialLastName,
  });

  final String? initialFirstName;
  final String? initialLastName;

  static Future<void> show(
    BuildContext context, {
    String? initialFirstName,
    String? initialLastName,
  }) {
    return showShadDialog(
      context: context,
      builder: (context) => SetDisplayNameDialog(
        initialFirstName: initialFirstName,
        initialLastName: initialLastName,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ShadTheme.of(context).colorScheme;
    final formKey = useMemoized(() => GlobalKey<ShadFormState>());
    final firstNameController = useTextEditingController(
      text: initialFirstName ?? '',
    );
    final lastNameController = useTextEditingController(
      text: initialLastName ?? '',
    );

    final isLoading = ref.watch(setDisplayNameControllerProvider).isLoading;

    ref.listen<AsyncValue<void>>(setDisplayNameControllerProvider, (
      previous,
      next,
    ) {
      next.whenOrNull(
        error: (error, _) => context.showFailureToast(error),
        data: (_) {
          if (previous?.isLoading != true) return;
          if (!context.mounted) return;
          Navigator.of(context).pop();
          context.showSuccessToast(title: 'Display name updated');
        },
      );
    });

    void onSubmit() {
      if (formKey.currentState?.saveAndValidate() ?? false) {
        ref
            .read(setDisplayNameControllerProvider.notifier)
            .save(
              firstName: firstNameController.text,
              lastName: lastNameController.text,
            );
      }
    }

    return ShadDialog(
      title: const Text('Set display name'),
      description: const Text(
        'Enter the name you want displayed in the dashboard.',
      ),
      actions: [
        ShadButton.outline(
          onPressed: isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ShadButton(
          onPressed: isLoading ? null : onSubmit,
          child: isLoading
              ? SpinKitThreeBounce(size: 16, color: colors.primaryForeground)
              : const Text('Save'),
        ),
      ],
      child: ShadForm(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: UIConstants.md),
            ShadInputFormField(
              id: 'firstName',
              label: const Text('First name'),
              controller: firstNameController,
              placeholder: const Text('First name'),
              autofocus: true,
              enabled: !isLoading,
              textInputAction: TextInputAction.next,
              validator: (v) {
                if (v.trim().isEmpty &&
                    lastNameController.text.trim().isEmpty) {
                  return 'Enter a first or last name';
                }
                return null;
              },
            ),
            const SizedBox(height: UIConstants.md),
            ShadInputFormField(
              id: 'lastName',
              label: const Text('Last name'),
              controller: lastNameController,
              placeholder: const Text('Last name'),
              enabled: !isLoading,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => onSubmit(),
            ),
            const SizedBox(height: UIConstants.sm),
          ],
        ),
      ),
    );
  }
}
