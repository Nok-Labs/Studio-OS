import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/errors/app_error_view.dart';
import 'package:studio_os/features/auth/ui/profile/controllers/profile_controller.dart';
import 'package:studio_os/features/auth/ui/profile/widgets/profile_form.dart';

/// Profile section body.
///
/// Kept presentation-only so the pane and the compact route can share it
/// without changing `ProfileForm` or `profileProvider` behavior.
class ProfileSection extends ConsumerWidget {
  const ProfileSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(profileProvider)
        .when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: UIConstants.xl),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
          error: (error, _) => _ProfileError(error: error),
          data: (profile) => ProfileForm(profile: profile),
        );
  }
}

class _ProfileError extends ConsumerWidget {
  const _ProfileError({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;
    final view = AppErrorView.from(error);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(view.title, style: theme.textTheme.bodyMedium),
        if (view.description case final description?) ...[
          const SizedBox(height: UIConstants.xs),
          Text(
            description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.mutedForeground,
            ),
          ),
        ],
        const SizedBox(height: UIConstants.md),
        ShadButton.outline(
          size: ShadButtonSize.sm,
          onPressed: () => ref.invalidate(profileProvider),
          child: const Text('Try again'),
        ),
      ],
    );
  }
}
