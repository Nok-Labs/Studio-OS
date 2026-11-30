import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';

/// Notifications section using flutter_hooks.
class NotificationsSection extends HookWidget {
  const NotificationsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    final blog = useState(true);
    final education = useState(true);
    final events = useState(false);
    final productNews = useState(true);
    final analytics = useState(true);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Notifications',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.foreground,
          ),
        ),
        const SizedBox(height: UIConstants.xs),
        Text(
          'Manage the notifications and updates you receive from Studio OS.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.mutedForeground,
          ),
        ),
        const SizedBox(height: UIConstants.xl),

        // Marketing Notifications
        Text(
          'Marketing',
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
              _NotificationRow(
                title: 'Blog',
                subtitle:
                    'Stay up to date on the trends from the technical visionaries building our next generation platform.',
                value: blog.value,
                onChanged: (val) => blog.value = val,
              ),
              Divider(height: 1, color: colors.border),
              _NotificationRow(
                title: 'Education and Resources',
                subtitle:
                    'Get the most from your Studio OS subscription with helpful guides, templates, and resources.',
                value: education.value,
                onChanged: (val) => education.value = val,
              ),
              Divider(height: 1, color: colors.border),
              _NotificationRow(
                title: 'Events',
                subtitle:
                    'Receive the latest updates on upcoming in-person and online events, conferences, and webinars.',
                value: events.value,
                onChanged: (val) => events.value = val,
              ),
              Divider(height: 1, color: colors.border),
              _NotificationRow(
                title: 'Product News and Promotions',
                subtitle:
                    'Learn about the latest Studio features, improvements, and promotions as soon as they launch.',
                value: productNews.value,
                onChanged: (val) => productNews.value = val,
              ),
            ],
          ),
        ),
        const SizedBox(height: UIConstants.xl),

        // Project / Domain Alerts
        Text(
          'Workspace Alerts',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.foreground,
          ),
        ),
        const SizedBox(height: UIConstants.sm),
        ShadCard(
          padding: EdgeInsets.zero,
          child: _NotificationRow(
            title: 'Analytics & Health',
            subtitle:
                'Gain visibility into project activity, error rates, and security events with automated digests.',
            value: analytics.value,
            onChanged: (val) => analytics.value = val,
          ),
        ),
        const SizedBox(height: UIConstants.xxl),
      ],
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: UIConstants.md,
        vertical: UIConstants.md,
      ),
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
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: UIConstants.md),
          ShadSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
