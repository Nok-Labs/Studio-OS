import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';

/// Invitation to finish a profile, shown under the first-run empty state.
///
/// It is a prompt, not a banner: it only exists while the profile has no
/// display name, and tapping it opens the profile section in Settings.
class ProfilePromptCard extends StatelessWidget {
  const ProfilePromptCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;
    final radius = ShadTheme.of(context).radius;

    return InkWell(
      onTap: onTap,
      borderRadius: radius,
      hoverColor: colors.muted,
      child: ShadCard(
        width: double.infinity,
        backgroundColor: Colors.transparent,
        padding: const EdgeInsets.all(UIConstants.md),
        title: Text('Complete your profile', style: theme.textTheme.titleSmall),
        description: Padding(
          padding: const EdgeInsets.only(top: UIConstants.xs),
          child: Text(
            'Your name shows up on tasks you create.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.mutedForeground,
            ),
          ),
        ),
        trailing: Icon(
          LucideIcons.arrowRight,
          size: 16,
          color: colors.mutedForeground,
        ),
      ),
    );
  }
}
