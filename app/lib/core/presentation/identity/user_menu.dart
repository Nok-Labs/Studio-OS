import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/identity/user_avatar.dart';
import 'package:studio_os/core/theme/color_scheme.dart';

/// The avatar, with the account menu hanging off it.
///
/// A popover rather than `PopupMenuButton`: shadcn has no dropdown, and
/// Material's popup would drop its own surface, elevation and colour scheme
/// into a shadcn screen.
///
/// Callbacks, not providers — the header is chrome, so the screen decides
/// where settings goes, what logging out does, and which theme the app should
/// be in.
class UserMenu extends HookConsumerWidget {
  const UserMenu({
    super.key,
    required this.displayName,
    required this.name,
    required this.email,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.onSettings,
    required this.onLogOut,
    this.avatarSize = 36,
  });

  /// Filled-in display name, used to seed the DiceBear avatar.
  final String displayName;

  /// Identity line at the top of the menu; [email] is the muted second line.
  final String name;
  final String email;

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  final VoidCallback onSettings;
  final VoidCallback onLogOut;
  final double avatarSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ShadTheme.of(context).colorScheme;
    final controller = useMemoized(() => ShadPopoverController());
    useEffect(() => controller.dispose, [controller]);

    /// Close first, then act: the menu should never linger over a new route.
    void run(VoidCallback action) {
      controller.hide();
      action();
    }

    return ShadPopover(
      controller: controller,
      // Menu padding is tighter than the default popover: rows own their inset.
      padding: const EdgeInsets.all(4),
      // follower (menu) top-right onto the target's (avatar) bottom-right, so
      // the menu hangs below and stays right-aligned. The naming reads
      // backwards: `childAlignment` is the menu's own anchor point.
      anchor: const ShadAnchor(
        childAlignment: Alignment.topRight,
        overlayAlignment: Alignment.bottomRight,
        offset: Offset(0, 8),
      ),
      popover: (context) => Material(
        type: MaterialType.transparency,
        child: SizedBox(
          width: 280,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Identity(name: name, email: email, displayName: displayName),
              Divider(height: 1, color: colors.border),

              _MenuRow(
                icon: LucideIcons.settings,
                label: 'Settings',
                iconColor: colors.mutedForeground,
                onTap: () => run(onSettings),
              ),

              Divider(height: 1, color: colors.border),

              // A control, not a destination: the menu stays open while the
              // theme changes, so you can see what you picked.
              _AppearanceRow(mode: themeMode, onChanged: onThemeModeChanged),

              Divider(height: 1, color: colors.border),

              // Destructive sits last and apart — it ends the session.
              _MenuRow(
                icon: LucideIcons.logOut,
                label: 'Log out',
                color: colors.destructive,
                hoverColor: colors.destructiveSurface,
                onTap: () => run(onLogOut),
              ),
            ],
          ),
        ),
      ),
      child: UserAvatar(
        displayName: displayName,
        size: avatarSize,
        onTap: controller.toggle,
      ),
    );
  }
}

/// Who you are, at the top of the menu. Read-only: edits live in Settings.
class _Identity extends StatelessWidget {
  const _Identity({
    required this.name,
    required this.email,
    required this.displayName,
  });

  final String name;
  final String email;
  final String displayName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: UIConstants.md,
        vertical: UIConstants.sm,
      ),
      child: Row(
        children: [
          UserAvatar(displayName: displayName, size: 32),
          const SizedBox(width: UIConstants.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.popoverForeground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Light / system / dark, as a three-way segmented toggle.
class _AppearanceRow extends StatelessWidget {
  const _AppearanceRow({required this.mode, required this.onChanged});

  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: UIConstants.md,
        vertical: UIConstants.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                LucideIcons.sunMoon,
                size: 16,
                color: colors.mutedForeground,
              ),
              const SizedBox(width: UIConstants.md),
              Text(
                'Appearance',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.popoverForeground,
                ),
              ),
            ],
          ),
          const SizedBox(height: UIConstants.sm),
          Container(
            height: 36,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: colors.muted,
              borderRadius: BorderRadius.circular(UIConstants.sm),
            ),
            child: Row(
              children: [
                _option(
                  context,
                  icon: LucideIcons.sun,
                  label: 'Light',
                  value: ThemeMode.light,
                ),
                _option(
                  context,
                  icon: LucideIcons.monitor,
                  label: 'System',
                  value: ThemeMode.system,
                ),
                _option(
                  context,
                  icon: LucideIcons.moon,
                  label: 'Dark',
                  value: ThemeMode.dark,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _option(
    BuildContext context, {
    required IconData icon,
    required String label,
    required ThemeMode value,
  }) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;
    final selected = mode == value;
    final foreground = selected ? colors.primary : colors.mutedForeground;

    return Expanded(
      child: InkWell(
        onTap: () => onChanged(value),
        borderRadius: BorderRadius.circular(UIConstants.sm - 2),
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        mouseCursor: SystemMouseCursors.click,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            // The selected segment lifts off the track in the brand tint.
            color: selected ? colors.brandSurface : Colors.transparent,
            borderRadius: BorderRadius.circular(UIConstants.sm - 2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: foreground),
              const SizedBox(width: UIConstants.xs),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: foreground,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.iconColor,
    this.hoverColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  final Color? iconColor;
  final Color? hoverColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;
    final foreground = color ?? colors.popoverForeground;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(UIConstants.sm - 2),
      hoverColor: hoverColor ?? colors.accent,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: UIConstants.md,
          vertical: UIConstants.sm,
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: iconColor ?? foreground),
            const SizedBox(width: UIConstants.md),
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}
