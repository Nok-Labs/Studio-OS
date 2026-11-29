import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/identity/initials.dart';
import 'package:studio_os/core/presentation/toast/toast_extensions.dart';
import 'package:studio_os/core/presentation/identity/user_avatar.dart';
import 'package:studio_os/core/presentation/layout/window_size.dart';
import 'package:studio_os/features/auth/data/models/profile.dart';
import 'package:studio_os/features/auth/ui/profile/controllers/profile_controller.dart';

/// Editable identity: names, display name, avatar URL.
///
/// The request only carries fields that actually changed — the server treats
/// absent fields as "leave alone", so an untouched form can't clobber a field
/// edited on another device.
class ProfileForm extends HookConsumerWidget {
  const ProfileForm({super.key, required this.profile});

  final ProfileData profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    final firstName = useTextEditingController(text: profile.firstName ?? '');
    final lastName = useTextEditingController(text: profile.lastName ?? '');
    final displayName = useTextEditingController(
      text: profile.displayName ?? '',
    );
    final avatarUrl = useTextEditingController(text: profile.avatarUrl ?? '');

    // Rebuild on keystrokes: the avatar preview and the dirty check both follow
    // the controllers.
    useValueListenable(firstName);
    useValueListenable(lastName);
    useValueListenable(displayName);
    final avatarValue = useValueListenable(avatarUrl).text.trim();

    final saving = useState(false);

    bool changed(String next, String? current) =>
        next.trim() != (current?.trim() ?? '');

    final dirty =
        changed(firstName.text, profile.firstName) ||
        changed(lastName.text, profile.lastName) ||
        changed(displayName.text, profile.displayName) ||
        changed(avatarUrl.text, profile.avatarUrl);

    Future<void> submit() async {
      if (saving.value) return;
      saving.value = true;

      final request = ProfileUpdateRequest(
        firstName: changed(firstName.text, profile.firstName)
            ? firstName.text.trim()
            : null,
        lastName: changed(lastName.text, profile.lastName)
            ? lastName.text.trim()
            : null,
        displayName: changed(displayName.text, profile.displayName)
            ? displayName.text.trim()
            : null,
        avatarUrl: changed(avatarUrl.text, profile.avatarUrl)
            ? (avatarUrl.text.trim().isEmpty ? null : avatarUrl.text.trim())
            : null,
      );

      final failure = await ref
          .read(profileProvider.notifier)
          .updateProfile(request);
      saving.value = false;
      if (!context.mounted) return;

      if (failure != null) {
        // Stay put: the form still holds the edits.
        context.showFailureToast(failure);
        return;
      }

      context.showSuccessToast(title: 'Profile updated');
      if (context.canPop()) context.pop();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: _AvatarPreview(
            initials: initialsOf(profile),
            url: avatarValue,
          ),
        ),
        const SizedBox(height: UIConstants.md),
        Center(
          child: Text(
            profile.email,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.mutedForeground,
            ),
          ),
        ),
        const SizedBox(height: UIConstants.xl),

        LayoutBuilder(
          builder: (context, constraints) {
            final narrow =
                windowSizeFor(constraints.maxWidth) == WindowSize.compact;

            final firstField = _TextRow(
              id: 'firstName',
              label: 'First name',
              controller: firstName,
              enabled: !saving.value,
            );
            final lastField = _TextRow(
              id: 'lastName',
              label: 'Last name',
              controller: lastName,
              enabled: !saving.value,
            );

            if (narrow) {
              return Column(
                children: [
                  firstField,
                  const SizedBox(height: UIConstants.md),
                  lastField,
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: firstField),
                const SizedBox(width: UIConstants.md),
                Expanded(child: lastField),
              ],
            );
          },
        ),
        const SizedBox(height: UIConstants.md),

        _TextRow(
          id: 'displayName',
          label: 'Display name',
          controller: displayName,
          enabled: !saving.value,
        ),
        const SizedBox(height: UIConstants.md),

        _TextRow(
          id: 'avatarUrl',
          label: 'Avatar URL',
          controller: avatarUrl,
          enabled: !saving.value,
          keyboardType: TextInputType.url,
        ),
        const SizedBox(height: UIConstants.xl),

        ShadButton(
          width: double.infinity,
          enabled: dirty && !saving.value,
          onPressed: dirty && !saving.value ? submit : null,
          child: saving.value
              ? SpinKitThreeBounce(size: 16, color: colors.primaryForeground)
              : const Text('Save changes'),
        ),
      ],
    );
  }
}

class _TextRow extends StatelessWidget {
  const _TextRow({
    required this.id,
    required this.label,
    required this.controller,
    required this.enabled,
    this.keyboardType,
  });

  final String id;
  final String label;
  final TextEditingController controller;
  final bool enabled;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return ShadInputFormField(
      id: id,
      label: Text(label),
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
    );
  }
}

/// Avatar preview: the URL when it loads, initials when it doesn't.
class _AvatarPreview extends StatelessWidget {
  const _AvatarPreview({required this.initials, required this.url});

  final String initials;
  final String url;

  @override
  Widget build(BuildContext context) {
    // Only hand a complete http(s) URL to the network loader: a half-typed
    // value would otherwise error on every keystroke.
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      return UserAvatar(initials: initials, size: 72);
    }

    return ClipOval(
      child: Image.network(
        url,
        width: 72,
        height: 72,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => UserAvatar(initials: initials, size: 72),
      ),
    );
  }
}
