import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';
import 'package:studio_os/core/presentation/identity/user_menu.dart';
import 'package:studio_os/core/presentation/layout/window_size.dart';

/// Dashboard top bar: wordmark on the left, create + avatar on the right.
///
/// Stateless on purpose — the screen owns the single `profileProvider` read
/// and passes the identity down, so the bar stays reusable when the shell takes
/// over the chrome.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    required this.size,
    required this.insets,
    required this.displayName,
    required this.name,
    required this.email,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.onCreate,
    required this.onSettings,
    required this.onLogOut,
    required this.onHome,
    required this.showLogo,
    this.search,
    this.onRefresh,
  });

  final WindowSize size;
  final Insets insets;
  final String displayName;
  final String name;
  final String email;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final VoidCallback onCreate;

  /// Optional search field. Owned by the screen so query state and the Ctrl+K
  /// focus node live where the list is filtered.
  final Widget? search;

  /// Refreshes the project list. Shown on medium+ where pull-to-refresh is not
  /// the primary gesture.
  final VoidCallback? onRefresh;

  /// Account menu destination and the end of the session, wired by the
  /// screen: chrome does not know routes or auth.
  final VoidCallback onSettings;
  final VoidCallback onLogOut;

  /// The wordmark doubles as the way home, the way it does on most product
  /// chrome. The screen supplies the destination.
  final VoidCallback onHome;

  /// Explicit, not inferred: while this screen is the only chrome it passes
  /// `true`; once the shell's rail/sidebar carries the logo, it passes `false`.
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
          children: [
            if (showLogo)
              Semantics(
                button: true,
                label: 'Studio OS home',
                child: InkWell(
                  onTap: onHome,
                  mouseCursor: SystemMouseCursors.click,
                  borderRadius: BorderRadius.circular(UIConstants.sm),
                  child: Padding(
                    // Vertical only: horizontal padding would push the mark
                    // off the page gutter. 24px mark + 8px above/below gives
                    // a 40px hit target inside the 56/64 bar.
                    padding: const EdgeInsets.symmetric(
                      vertical: UIConstants.sm,
                    ),
                    child: SvgPicture.asset(
                      theme.brightness == Brightness.dark
                          ? 'assets/svgs/logo/white_full.svg'
                          : 'assets/svgs/logo/black_full.svg',
                      height: UIConstants.lg,
                      colorFilter: ColorFilter.mode(
                        colors.foreground,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              )
            else
              const SizedBox.shrink(),

            if (search != null)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: insets.stack),
                  child: Align(
                    alignment: size == WindowSize.compact
                        ? Alignment.centerRight
                        : Alignment.center,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: search!,
                    ),
                  ),
                ),
              )
            else
              const Spacer(),

            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onRefresh != null && size != WindowSize.compact) ...[
                  ShadTooltip(
                    builder: (context) => const Text('Refresh projects'),
                    child: ShadIconButton.ghost(
                      onPressed: onRefresh,
                      width: 36,
                      height: 36,
                      iconSize: 18,
                      icon: const Icon(LucideIcons.refreshCw),
                    ),
                  ),
                  SizedBox(width: insets.stack),
                ],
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
                  // Outline, not filled: the header is chrome, and the primary
                  // action belongs to the body (the empty-state CTA) or the
                  // page's own flow. A 32px bar button keeps the chrome quiet.
                  ShadButton.outline(
                    onPressed: onCreate,
                    size: ShadButtonSize.sm,
                    height: 32,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    leading: const Icon(LucideIcons.plus, size: 14),
                    child: const Text('Create project'),
                  ),
                SizedBox(width: insets.stack),
                UserMenu(
                  displayName: displayName,
                  name: name,
                  email: email,
                  themeMode: themeMode,
                  onThemeModeChanged: onThemeModeChanged,
                  onSettings: onSettings,
                  onLogOut: onLogOut,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
