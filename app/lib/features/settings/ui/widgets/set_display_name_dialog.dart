import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/toast/toast_extensions.dart';
import 'package:studio_os/features/auth/data/models/profile.dart';
import 'package:studio_os/features/auth/ui/profile/controllers/profile_controller.dart';

/// Modal dialog card to set or edit first and last name using flutter_hooks.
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
    final isLoading = useState(false);
    final errorMessage = useState<String?>(null);

    Future<void> handleSave() async {
      final firstName = firstNameController.text.trim();
      final lastName = lastNameController.text.trim();

      if (firstName.isEmpty && lastName.isEmpty) {
        errorMessage.value = 'Please enter at least a first name or last name.';
        return;
      }

      isLoading.value = true;
      errorMessage.value = null;

      final displayName = [
        firstName,
        lastName,
      ].where((s) => s.isNotEmpty).join(' ');

      final failure = await ref
          .read(profileProvider.notifier)
          .updateProfile(
            ProfileUpdateRequest(
              firstName: firstName.isNotEmpty ? firstName : null,
              lastName: lastName.isNotEmpty ? lastName : null,
              displayName: displayName.isNotEmpty ? displayName : null,
            ),
          );

      isLoading.value = false;

      if (!context.mounted) return;

      if (failure != null) {
        errorMessage.value = failure.message;
        context.showErrorToast(title: failure.message);
      } else {
        Navigator.of(context).pop();
        context.showSuccessToast(title: 'Display name updated');
      }
    }

    return ShadDialog(
      title: const Text('Set display name'),
      description: const Text(
        'Enter the name you want displayed in the dashboard.',
      ),
      actions: [
        ShadButton.outline(
          onPressed: isLoading.value ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ShadButton(
          onPressed: isLoading.value ? null : handleSave,
          child: isLoading.value
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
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
            Text(
              'First name',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: colors.foreground,
              ),
            ),
            const SizedBox(height: UIConstants.xs),
            ShadInput(
              controller: firstNameController,
              placeholder: const Text('First name'),
              autofocus: true,
            ),
            const SizedBox(height: UIConstants.md),
            Text(
              'Last name',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: colors.foreground,
              ),
            ),
            const SizedBox(height: UIConstants.xs),
            ShadInput(
              controller: lastNameController,
              placeholder: const Text('Last name'),
            ),
            if (errorMessage.value != null) ...[
              const SizedBox(height: UIConstants.sm),
              Text(
                errorMessage.value!,
                style: TextStyle(color: colors.destructive, fontSize: 13),
              ),
            ],
            const SizedBox(height: UIConstants.sm),
          ],
        ),
      ),
    );
  }
}
