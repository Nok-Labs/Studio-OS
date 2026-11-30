import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/theme/color_scheme.dart';
import 'package:studio_os/features/settings/ui/widgets/change_password_dialog.dart';

/// Authentication section matching Cloudflare reference.
class AuthenticationSection extends StatelessWidget {
  const AuthenticationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Authentication',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.foreground,
          ),
        ),
        const SizedBox(height: UIConstants.xs),
        Text(
          'Manage your password and two-factor authentication methods to keep your account secure.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.mutedForeground,
          ),
        ),
        const SizedBox(height: UIConstants.xl),

        // Two-Factor Authentication
        Row(
          children: [
            Text(
              'Two-Factor Authentication',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.foreground,
              ),
            ),
            const SizedBox(width: UIConstants.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: colors.muted.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Inactive',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: colors.mutedForeground,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: UIConstants.sm),
        ShadCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _AuthActionRow(
                title: 'Security Key Authentication',
                description:
                    'Increase your account security by adding a hardware security key as a two-factor authentication method.',
                buttonText: 'Add key',
                icon: LucideIcons.keyRound,
                onPressed: () {
                  _showFeatureNotice(context, 'Security Key Authentication');
                },
              ),
              Divider(height: 1, color: colors.border),
              _AuthActionRow(
                title: 'Mobile App Authentication',
                description:
                    'Secure your account with TOTP two-factor authentication.',
                buttonText: 'Set up',
                icon: LucideIcons.smartphone,
                onPressed: () {
                  _showFeatureNotice(context, 'Mobile App Authentication');
                },
              ),
              Divider(height: 1, color: colors.border),
              _AuthActionRow(
                title: 'Email Authentication',
                description:
                    'Receive authentication codes via email as a two-factor authentication method.',
                buttonText: 'Enable',
                icon: LucideIcons.mail,
                onPressed: () {
                  _showFeatureNotice(context, 'Email Authentication');
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: UIConstants.xl),

        // Password & Login
        Text(
          'Password & Login',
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
              _AuthActionRow(
                title: 'Password',
                description:
                    'Change your password at any time. This will not affect your two-factor authentication setup.',
                buttonText: 'Change password',
                icon: LucideIcons.lock,
                onPressed: () => ChangePasswordDialog.show(context),
              ),
              Divider(height: 1, color: colors.border),

              // Social login
              Padding(
                padding: const EdgeInsets.all(UIConstants.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Social login',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.foreground,
                          ),
                        ),
                        const SizedBox(width: UIConstants.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: colors.brandSurface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Active',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: colors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: UIConstants.md),
                    const _SocialRow(
                      provider: 'Google',
                      connected: true,
                      date: '2026-07-15',
                    ),
                    Divider(height: 1, color: colors.border),
                    const _SocialRow(
                      provider: 'Apple',
                      connected: false,
                      date: '—',
                    ),
                    Divider(height: 1, color: colors.border),
                    const _SocialRow(
                      provider: 'GitHub',
                      connected: false,
                      date: '—',
                    ),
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

  void _showFeatureNotice(BuildContext context, String title) {
    showShadDialog(
      context: context,
      builder: (dialogContext) => ShadDialog(
        title: Text(title),
        description: const Text(
          'Two-factor authentication enrollment will be available in the upcoming release.',
        ),
        actions: [
          ShadButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _AuthActionRow extends StatelessWidget {
  const _AuthActionRow({
    required this.title,
    required this.description,
    required this.buttonText,
    required this.icon,
    required this.onPressed,
  });

  final String title;
  final String description;
  final String buttonText;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(UIConstants.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.foreground,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: UIConstants.md),
          ShadButton.outline(
            size: ShadButtonSize.sm,
            onPressed: onPressed,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14),
                const SizedBox(width: 6),
                Text(buttonText),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialRow extends StatelessWidget {
  const _SocialRow({
    required this.provider,
    required this.connected,
    required this.date,
  });

  final String provider;
  final bool connected;
  final String date;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: UIConstants.sm + 2),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              provider,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: colors.foreground,
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: connected ? colors.primary : colors.mutedForeground,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  connected ? 'Connected' : 'Not connected',
                  style: TextStyle(
                    fontSize: 13,
                    color: connected ? colors.primary : colors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          Text(
            date,
            style: TextStyle(fontSize: 13, color: colors.mutedForeground),
          ),
        ],
      ),
    );
  }
}
