import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/theme/color_scheme.dart';
import 'package:studio_os/features/auth/controllers/session_controller.dart';

/// Active sessions section matching Cloudflare reference.
class ActiveSessionsSection extends ConsumerWidget {
  const ActiveSessionsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Active sessions',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.foreground,
          ),
        ),
        const SizedBox(height: UIConstants.xs),
        Text(
          'Active devices and sessions on your account.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.mutedForeground,
          ),
        ),
        const SizedBox(height: UIConstants.xl),

        // Current Session Card
        ShadCard(
          padding: const EdgeInsets.all(UIConstants.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(LucideIcons.monitor, size: 20),
                      const SizedBox(width: UIConstants.sm),
                      Text(
                        'Linux',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.foreground,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: colors.brandSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: colors.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      'Current Session',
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
              const _SessionInfoRow(
                icon: LucideIcons.globe,
                label: 'Client',
                value: 'Studio Desktop App · IP: 127.0.0.1',
              ),
              const SizedBox(height: UIConstants.xs),
              const _SessionInfoRow(
                icon: LucideIcons.clock,
                label: 'Status',
                value: 'Login: Today · Last seen: a few seconds ago',
              ),
              const SizedBox(height: UIConstants.xs),
              const _SessionInfoRow(
                icon: LucideIcons.mapPin,
                label: 'Location',
                value: 'Localhost',
              ),
              const SizedBox(height: UIConstants.lg),
              Divider(height: 1, color: colors.border),
              const SizedBox(height: UIConstants.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ShadButton.outline(
                    size: ShadButtonSize.sm,
                    onPressed: () async {
                      try {
                        await ref.read(sessionProvider.notifier).logOut();
                      } catch (_) {}
                      if (context.mounted) context.goNamed('login');
                    },
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(LucideIcons.logOut, size: 14),
                        SizedBox(width: 6),
                        Text('Log out'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: UIConstants.xxl),
      ],
    );
  }
}

class _SessionInfoRow extends StatelessWidget {
  const _SessionInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 14, color: colors.mutedForeground),
          const SizedBox(width: UIConstants.sm),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: colors.mutedForeground,
            ),
          ),
          Text(value, style: TextStyle(fontSize: 13, color: colors.foreground)),
        ],
      ),
    );
  }
}
