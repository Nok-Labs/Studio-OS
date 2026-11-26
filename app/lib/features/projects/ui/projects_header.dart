import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/responsive.dart';
import 'package:studio_os/core/presentation/user_avatar.dart';
import 'package:studio_os/core/presentation/window_size.dart';

/// The projects top bar: wordmark on the left, create + avatar on the right.
///
/// Stateless on purpose — the screen owns the single `profileProvider` watch
/// and passes [initials] down, so this widget stays reusable when the shell
/// takes over the chrome.
class ProjectsHeader extends StatelessWidget {
  const ProjectsHeader({
    super.key,
    required this.size,
    required this.insets,
    required this.initials,
    required this.onCreate,
    required this.showLogo,
  });

  final WindowSize size;
  final Insets insets;
  final String initials;
  final VoidCallback onCreate;

  /// Whether this screen renders the wordmark. Explicit, not inferred: while
  /// the screen is the only chrome it passes `true`; S13 passes `false` once
  /// the shell's rail/sidebar carries the logo.
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    // A top bar has a designed height; it isn't derived from a spacing scale.
    // M3's window classes use 56 for compact and 64 from medium up. Spacing
    // tokens apply horizontally only, so the bar still lines up with the page
    // gutters without growing taller as the window widens.
    final barHeight = size == WindowSize.compact ? 56.0 : 64.0;

    return SizedBox(
      height: barHeight,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: insets.page),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (showLogo)
              SvgPicture.asset(
                theme.brightness == Brightness.dark
                    ? 'assets/svgs/logo/white_full.svg'
                    : 'assets/svgs/logo/black_full.svg',
                height: UIConstants.lg,
                colorFilter: ColorFilter.mode(
                  colors.foreground,
                  BlendMode.srcIn,
                ),
              )
            else
              const SizedBox.shrink(),

            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (size == WindowSize.compact)
                  // Icon-only: the tooltip is the label.
                  ShadTooltip(
                    builder: (context) => const Text('Create project'),
                    child: ShadIconButton.ghost(
                      onPressed: onCreate,
                      width: 36,
                      height: 36,
                      iconSize: 18,
                      icon: const Icon(LucideIcons.plus),
                    ),
                  )
                else
                  ShadButton(
                    onPressed: onCreate,
                    size: ShadButtonSize.sm,
                    leading: const Icon(LucideIcons.plus, size: 16),
                    child: const Text('Create project'),
                  ),
                SizedBox(width: insets.stack),
                // No tap target yet: the account route arrives with the shell.
                UserAvatar(initials: initials),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
