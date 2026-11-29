import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/errors/app_error_view.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';
import 'package:studio_os/core/presentation/layout/window_size.dart';
import 'package:studio_os/features/auth/ui/profile/controllers/profile_controller.dart';
import 'package:studio_os/features/auth/ui/profile/widgets/profile_form.dart';

/// Account settings. Profile is the first section; more sections land here
/// rather than in the account menu, which stays a short list of destinations.
///
/// Same frame as the dashboard: bar, divider, body. The body centres at 480
/// and scrolls, so a short window or an open keyboard never clips the submit
/// button.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Local width: this screen may later sit inside the shell's rail.
        final size = windowSizeFor(constraints.maxWidth);
        final insets = Insets.of(size);
        final barHeight = size == WindowSize.compact ? 56.0 : 64.0;

        return Scaffold(
          backgroundColor: colors.background,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                SizedBox(
                  height: barHeight,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: insets.page),
                    child: Row(
                      children: [
                        ShadIconButton.ghost(
                          width: 32,
                          height: 32,
                          iconSize: 18,
                          icon: const Icon(LucideIcons.arrowLeft),
                          onPressed: () => context.canPop()
                              ? context.pop()
                              : context.goNamed('dashboard'),
                        ),
                        SizedBox(width: insets.stack),
                        Text('Settings', style: theme.textTheme.titleMedium),
                      ],
                    ),
                  ),
                ),
                Divider(height: 1, color: colors.border),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      insets.page,
                      insets.section,
                      insets.page,
                      insets.section + MediaQuery.paddingOf(context).bottom,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('Profile', style: theme.textTheme.titleSmall),
                            const SizedBox(height: UIConstants.xs),
                            Text(
                              'How you appear across your workspace.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.mutedForeground,
                              ),
                            ),
                            const SizedBox(height: UIConstants.lg),
                            const _ProfileSection(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Profile loads on its own so a failed fetch only breaks this section.
class _ProfileSection extends ConsumerWidget {
  const _ProfileSection();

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
