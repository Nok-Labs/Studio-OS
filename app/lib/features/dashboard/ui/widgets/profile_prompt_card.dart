import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';

/// Invitation to finish a profile, shown under the first-run empty state.
///
/// It is a prompt, not a banner: it only exists while the profile has no
/// display name, and tapping it opens the profile section in Settings.
class ProfilePromptCard extends StatefulWidget {
  const ProfilePromptCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  State<ProfilePromptCard> createState() => _ProfilePromptCardState();
}

class _ProfilePromptCardState extends State<ProfilePromptCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: ShadTheme.of(context).radius,
        // The card paints its own surface, so the ripple would land behind it.
        // Hover feedback is the surface shift below instead.
        hoverColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
        child: ShadCard(
          width: double.infinity,
          backgroundColor: _hovered ? colors.muted : colors.card,
          padding: const EdgeInsets.all(UIConstants.md),
          title: Text(
            'Complete your profile',
            style: theme.textTheme.titleSmall,
          ),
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
      ),
    );
  }
}
