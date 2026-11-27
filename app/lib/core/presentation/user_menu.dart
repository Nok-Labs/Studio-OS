import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/user_avatar.dart';
import 'package:studio_os/core/theme/color_scheme.dart';

/// The avatar, with the account menu hanging off it.
///
/// A popover rather than `PopupMenuButton`: shadcn has no dropdown, and
/// Material's popup would drop its own surface, elevation and colour scheme
/// into a shadcn screen.
///
/// Callbacks, not providers — the header is chrome, so the screen decides
/// where profile and settings go, what logging out does, and which theme the
/// app should be in.
class UserMenu extends StatefulWidget {
  const UserMenu({
    super.key,
    required this.initials,
    required this.name,
    required this.email,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.onProfile,
    required this.onSettings,
    required this.onLogOut,
    this.avatarSize = 36,
  });

  final String initials;

  /// Identity line at the top of the menu; [email] is the muted second line.
  final String name;
  final String email;

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  final VoidCallback onProfile;
  final VoidCallback onSettings;
  final VoidCallback onLogOut;
  final double avatarSize;

  @override
  State<UserMenu> createState() => _UserMenuState();
}

class _UserMenuState extends State<UserMenu> {
  final _controller = ShadPopoverController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Close first, then act: the menu should never linger over a new route.
  void _run(VoidCallback action) {
    _controller.hide();
    action();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return ShadPopover(
      controller: _controller,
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
          width: 240,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Identity(
                name: widget.name,
                email: widget.email,
                initials: widget.initials,
              ),
              Divider(height: 1, color: colors.border),

              _MenuRow(
                icon: LucideIcons.user,
                label: 'Profile',
                iconColor: colors.primary,
                onTap: () => _run(widget.onProfile),
              ),
              _MenuRow(
                icon: LucideIcons.settings,
                label: 'Settings',
                iconColor: colors.mutedForeground,
                onTap: () => _run(widget.onSettings),
              ),

              Divider(height: 1, color: colors.border),

              // A control, not a destination: the menu stays open while the
              // theme changes, so you can see what you picked.
              _AppearanceRow(
                mode: widget.themeMode,
                onChanged: widget.onThemeModeChanged,
              ),

              Divider(height: 1, color: colors.border),

              // Destructive sits last and apart — it ends the session.
              _MenuRow(
                icon: LucideIcons.logOut,
                label: 'Log out',
                color: colors.destructive,
                hoverColor: colors.destructiveSurface,
                onTap: () => _run(widget.onLogOut),
              ),
            ],
          ),
        ),
      ),
      child: UserAvatar(
        initials: widget.initials,
        size: widget.avatarSize,
        onTap: _controller.toggle,
      ),
    );
  }
}

/// Who you are, at the top of the menu. Read-only: profile lives one row down.
class _Identity extends StatelessWidget {
  const _Identity({
    required this.name,
    required this.email,
    required this.initials,
  });

  final String name;
  final String email;
  final String initials;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(UIConstants.sm),
      child: Row(
        children: [
          UserAvatar(initials: initials, size: 32),
          const SizedBox(width: UIConstants.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.popoverForeground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (email.isNotEmpty)
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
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
///
/// Label above, control below at full width: three segments squeezed beside a
/// label need >= 100px of label room and read as an afterthought.
class _AppearanceRow extends StatelessWidget {
  const _AppearanceRow({required this.mode, required this.onChanged});

  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        UIConstants.sm,
        UIConstants.sm,
        UIConstants.sm,
        UIConstants.xs,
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
              const SizedBox(width: UIConstants.sm),
              Text(
                'Appearance',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.popoverForeground,
                ),
              ),
            ],
          ),
          const SizedBox(height: UIConstants.sm),
          Container(
            height: 30,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: colors.muted,
              borderRadius: BorderRadius.circular(UIConstants.sm),
            ),
            child: Row(
              children: [
                _ThemeOption(
                  icon: LucideIcons.sun,
                  label: 'Light',
                  selected: mode == ThemeMode.light,
                  onTap: () => onChanged(ThemeMode.light),
                ),
                _ThemeOption(
                  icon: LucideIcons.monitor,
                  label: 'System',
                  selected: mode == ThemeMode.system,
                  onTap: () => onChanged(ThemeMode.system),
                ),
                _ThemeOption(
                  icon: LucideIcons.moon,
                  label: 'Dark',
                  selected: mode == ThemeMode.dark,
                  onTap: () => onChanged(ThemeMode.dark),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;
    final foreground = selected ? colors.primary : colors.mutedForeground;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(UIConstants.sm - 2),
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
              Icon(icon, size: 13, color: foreground),
              const SizedBox(width: UIConstants.xs),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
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

  /// Text colour; defaults to the popover foreground.
  final Color? color;

  /// Icon colour when it should differ from the text (e.g. brand tint).
  final Color? iconColor;

  final Color? hoverColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;
    final foreground = color ?? colors.popoverForeground;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(UIConstants.sm),
      hoverColor: hoverColor ?? colors.accent,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: UIConstants.sm,
          vertical: UIConstants.sm,
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: iconColor ?? foreground),
            const SizedBox(width: UIConstants.sm),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}
