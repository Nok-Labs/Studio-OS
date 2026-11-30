import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/toast/toast_extensions.dart';
import 'package:studio_os/core/providers/theme_provider.dart';
import 'package:studio_os/core/theme/color_scheme.dart';
import 'package:studio_os/features/auth/controllers/session_controller.dart';
import 'package:studio_os/features/auth/data/models/profile.dart';
import 'package:studio_os/features/auth/ui/profile/controllers/profile_controller.dart';
import 'package:studio_os/features/settings/ui/widgets/set_display_name_dialog.dart';

/// General section: preferences and account management using flutter_hooks and hooks_riverpod.
class GeneralSection extends HookConsumerWidget {
  const GeneralSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;
    final profile = ref.watch(profileProvider).value;
    final themeMode = ref.watch(themeModeProvider);

    final keyboardShortcuts = useState(true);

    final email = profile?.email ?? '';
    final isVerified = profile?.isVerified ?? false;

    final customName = (profile?.displayName?.trim().isNotEmpty ?? false)
        ? profile!.displayName!.trim()
        : [
            profile?.firstName,
            profile?.lastName,
          ].where((s) => s != null && s.trim().isNotEmpty).join(' ');
    final hasCustomName = customName.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Page Header
        Text(
          'General',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.foreground,
          ),
        ),
        const SizedBox(height: UIConstants.xs),
        Text(
          email.isNotEmpty
              ? '$email · Member since 2026'
              : 'Workspace settings and personal preferences',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.mutedForeground,
          ),
        ),
        const SizedBox(height: UIConstants.xl),

        // Section 1: Preferences
        Text(
          'Preferences',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.foreground,
          ),
        ),
        const SizedBox(height: UIConstants.sm),
        ShadCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              // Display name row
              _SettingRow(
                label: 'Display name',
                child: hasCustomName
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            customName,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: UIConstants.sm),
                          ShadButton.outline(
                            size: ShadButtonSize.sm,
                            onPressed: () =>
                                _openDisplayNameDialog(context, profile),
                            child: const Text('Edit'),
                          ),
                        ],
                      )
                    : ShadButton.outline(
                        size: ShadButtonSize.sm,
                        onPressed: () =>
                            _openDisplayNameDialog(context, profile),
                        child: const Text('Set display name'),
                      ),
              ),
              Divider(height: 1, color: colors.border),

              // Email row
              _SettingRow(
                label: 'Email',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isVerified
                            ? colors.brandSurface
                            : colors.muted.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isVerified
                              ? colors.primary.withValues(alpha: 0.3)
                              : colors.border,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isVerified
                                  ? colors.primary
                                  : colors.mutedForeground,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isVerified ? 'Verified' : 'Unverified',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isVerified
                                  ? colors.primary
                                  : colors.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: UIConstants.sm),
                    Text(
                      email,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.foreground,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: colors.border),

              // Language row
              _SettingRow(
                label: 'Language',
                child: ShadButton.outline(
                  size: ShadButtonSize.sm,
                  enabled: false,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('English (US)'),
                      SizedBox(width: 4),
                      Icon(LucideIcons.chevronsUpDown, size: 14),
                    ],
                  ),
                ),
              ),
              Divider(height: 1, color: colors.border),

              // Appearance row
              _SettingRow(
                label: 'Appearance',
                child: ShadSelect<ThemeMode>(
                  initialValue: themeMode,
                  onChanged: (mode) {
                    if (mode != null) {
                      ref.read(themeModeProvider.notifier).setThemeMode(mode);
                    }
                  },
                  placeholder: const Text('Theme'),
                  options: const [
                    ShadOption(
                      value: ThemeMode.system,
                      child: Row(
                        children: [
                          Icon(LucideIcons.monitor, size: 14),
                          SizedBox(width: 8),
                          Text('System'),
                        ],
                      ),
                    ),
                    ShadOption(
                      value: ThemeMode.light,
                      child: Row(
                        children: [
                          Icon(LucideIcons.sun, size: 14),
                          SizedBox(width: 8),
                          Text('Light'),
                        ],
                      ),
                    ),
                    ShadOption(
                      value: ThemeMode.dark,
                      child: Row(
                        children: [
                          Icon(LucideIcons.moon, size: 14),
                          SizedBox(width: 8),
                          Text('Dark'),
                        ],
                      ),
                    ),
                  ],
                  selectedOptionBuilder: (context, value) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(switch (value) {
                          ThemeMode.light => LucideIcons.sun,
                          ThemeMode.dark => LucideIcons.moon,
                          ThemeMode.system => LucideIcons.monitor,
                        }, size: 14),
                        const SizedBox(width: 8),
                        Text(switch (value) {
                          ThemeMode.light => 'Light',
                          ThemeMode.dark => 'Dark',
                          ThemeMode.system => 'System',
                        }),
                      ],
                    );
                  },
                ),
              ),
              Divider(height: 1, color: colors.border),

              // Timezone row
              _SettingRow(
                label: 'Timezone',
                child: ShadButton.outline(
                  size: ShadButtonSize.sm,
                  enabled: false,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('GMT+1 (Local)'),
                      SizedBox(width: 4),
                      Icon(LucideIcons.chevronsUpDown, size: 14),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: UIConstants.xl),

        // Section 2: Features
        Text(
          'Features',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.foreground,
          ),
        ),
        const SizedBox(height: UIConstants.sm),
        ShadCard(
          padding: const EdgeInsets.all(UIConstants.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Keyboard shortcuts',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.foreground,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Use keyboard shortcuts to quickly navigate and perform actions across the dashboard. Press ? to view all available shortcuts.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: UIConstants.md),
              ShadSwitch(
                value: keyboardShortcuts.value,
                onChanged: (val) => keyboardShortcuts.value = val,
              ),
            ],
          ),
        ),
        const SizedBox(height: UIConstants.xl),

        // Section 3: Account (Delete profile / Danger zone)
        Text(
          'Account',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.foreground,
          ),
        ),
        const SizedBox(height: UIConstants.sm),
        ShadCard(
          padding: const EdgeInsets.all(UIConstants.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Delete your profile',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.foreground,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          LucideIcons.info,
                          size: 14,
                          color: colors.mutedForeground,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email.isNotEmpty
                          ? 'Permanently delete the user $email and all associated data.'
                          : 'Permanently delete your profile and account data.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: UIConstants.md),
              ShadButton.destructive(
                size: ShadButtonSize.sm,
                onPressed: () => _confirmDeleteUser(context, ref),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.trash2, size: 14),
                    SizedBox(width: 6),
                    Text('Delete user'),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: UIConstants.xxl),
      ],
    );
  }

  void _openDisplayNameDialog(BuildContext context, ProfileData? profile) {
    SetDisplayNameDialog.show(
      context,
      initialFirstName: profile?.firstName,
      initialLastName: profile?.lastName,
    );
  }

  void _confirmDeleteUser(BuildContext context, WidgetRef ref) {
    showShadDialog(
      context: context,
      builder: (dialogContext) => ShadDialog(
        title: const Text('Delete Account'),
        description: const Text(
          'Are you sure you want to delete your account? This action cannot be undone.',
        ),
        actions: [
          ShadButton.outline(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ShadButton.destructive(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              final failure = await ref
                  .read(profileProvider.notifier)
                  .deleteAccount();
              if (!context.mounted) return;

              if (failure != null) {
                context.showErrorToast(title: failure.message);
              } else {
                try {
                  await ref.read(sessionProvider.notifier).logOut();
                } catch (_) {}
                if (context.mounted) {
                  context.goNamed('login');
                  context.showSuccessToast(
                    title: 'Account deleted successfully',
                  );
                }
              }
            },
            child: const Text('Yes, delete account'),
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: UIConstants.md,
        vertical: UIConstants.sm + 4,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: colors.foreground,
            ),
          ),
          child,
        ],
      ),
    );
  }
}
