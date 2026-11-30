import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/toast/toast_extensions.dart';
import 'package:studio_os/features/auth/data/repository/auth_repository.dart';

/// Modal dialog to change account password using flutter_hooks and hooks_riverpod.
class ChangePasswordDialog extends HookConsumerWidget {
  const ChangePasswordDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showShadDialog(
      context: context,
      builder: (context) => const ChangePasswordDialog(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ShadTheme.of(context).colorScheme;

    final formKey = useMemoized(() => GlobalKey<ShadFormState>());
    final oldPasswordController = useTextEditingController();
    final newPasswordController = useTextEditingController();
    final confirmPasswordController = useTextEditingController();
    final isLoading = useState(false);
    final errorMessage = useState<String?>(null);

    Future<void> handleChangePassword() async {
      final oldPassword = oldPasswordController.text;
      final newPassword = newPasswordController.text;
      final confirmPassword = confirmPasswordController.text;

      if (oldPassword.isEmpty || newPassword.isEmpty) {
        errorMessage.value = 'Please fill in all password fields.';
        return;
      }

      if (newPassword.length < 8) {
        errorMessage.value = 'New password must be at least 8 characters long.';
        return;
      }

      if (newPassword != confirmPassword) {
        errorMessage.value = 'New passwords do not match.';
        return;
      }

      isLoading.value = true;
      errorMessage.value = null;

      final result = await ref
          .read(authRepositoryProvider)
          .changePassword(oldPassword: oldPassword, newPassword: newPassword);

      isLoading.value = false;

      if (!context.mounted) return;

      result.fold(
        ifLeft: (failure) {
          errorMessage.value = failure.message;
          context.showErrorToast(title: failure.message);
        },
        ifRight: (_) {
          Navigator.of(context).pop();
          context.showSuccessToast(title: 'Password changed successfully');
        },
      );
    }

    return ShadDialog(
      title: const Text('Change Password'),
      description: const Text(
        'Enter your current password and choose a new password.',
      ),
      actions: [
        ShadButton.outline(
          onPressed: isLoading.value ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ShadButton(
          onPressed: isLoading.value ? null : handleChangePassword,
          child: isLoading.value
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save Password'),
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
              'Current password',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: colors.foreground,
              ),
            ),
            const SizedBox(height: UIConstants.xs),
            ShadInput(
              controller: oldPasswordController,
              obscureText: true,
              placeholder: const Text('Current password'),
              autofocus: true,
            ),
            const SizedBox(height: UIConstants.md),
            Text(
              'New password',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: colors.foreground,
              ),
            ),
            const SizedBox(height: UIConstants.xs),
            ShadInput(
              controller: newPasswordController,
              obscureText: true,
              placeholder: const Text('At least 8 characters'),
            ),
            const SizedBox(height: UIConstants.md),
            Text(
              'Confirm new password',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: colors.foreground,
              ),
            ),
            const SizedBox(height: UIConstants.xs),
            ShadInput(
              controller: confirmPasswordController,
              obscureText: true,
              placeholder: const Text('Re-enter new password'),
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
