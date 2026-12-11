import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/widgets/appearance_menu.dart';
import 'package:studio_os/core/presentation/widgets/user_avatar.dart';
import 'package:studio_os/core/utils/initials.dart';
import 'package:studio_os/features/auth/controllers/session_controller.dart';
import 'package:studio_os/features/auth/data/models/profile.dart';
import 'package:studio_os/features/auth/ui/profile/controllers/profile_controller.dart';

/// Pinned bottom of the rail: identity, appearance, global actions.
class NavRailFooter extends HookConsumerWidget {
  const NavRailFooter({super.key, required this.collapsed});

  final bool collapsed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shad = ShadTheme.of(context);
    final routeName = GoRouterState.of(context).name;
    final profile = ref.watch(profileProvider).value;
    final name = profile == null ? 'Account' : displayNameOf(profile);
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();
    final needsProfile = profile != null && !hasCompleteName(profile);

    final appearance = useMemoized(ShadPopoverController.new);
    useEffect(() => appearance.dispose, [appearance]);

    Future<void> logOut() async {
      await ref.read(sessionProvider.notifier).logOut();
      if (context.mounted) context.goNamed('login');
    }

    final appearancePopover = ShadPopover(
      controller: appearance,
      anchor: const ShadAnchorAuto(
        followerAnchor: Alignment.bottomRight,
        targetAnchor: Alignment.topRight,
        offset: Offset(0, 4),
      ),
      popover: (context) => Material(
        type: MaterialType.transparency,
        child: SizedBox(
          width: 180,
          child: AppearanceMenu(onClose: appearance.hide),
        ),
      ),
      child: _FooterAction(
        label: 'Appearance',
        icon: LucideIcons.sunMoon,
        collapsed: collapsed,
        onPressed: appearance.toggle,
        trailing: Icon(
          LucideIcons.chevronRight,
          size: 14,
          color: shad.colorScheme.mutedForeground,
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: collapsed ? 12 : 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: collapsed
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.stretch,
        children: [
          const ShadSeparator.horizontal(margin: EdgeInsets.zero),
          const SizedBox(height: 12),

          _AccountCard(
            collapsed: collapsed,
            profile: profile,
            name: name,
            initial: initial,
            avatarSeed: profile?.id ?? 'studio',
          ),

          if (needsProfile) ...[
            const SizedBox(height: 10),
            buildProfilePrompt(context),
          ],

          const SizedBox(height: 12),
          const ShadSeparator.horizontal(margin: EdgeInsets.zero),
          const SizedBox(height: 8),

          appearancePopover,
          _FooterAction(
            label: 'Settings',
            icon: LucideIcons.settings,
            collapsed: collapsed,
            selected: routeName == 'settings',
            showDot: needsProfile,
            onPressed: () => context.goNamed('settings'),
          ),
          _FooterAction(
            label: 'Help',
            icon: LucideIcons.helpCircle,
            collapsed: collapsed,
            selected: routeName == 'help',
            onPressed: () => context.goNamed('help'),
          ),

          const SizedBox(height: 4),
          const ShadSeparator.horizontal(margin: EdgeInsets.zero),
          const SizedBox(height: 4),

          _FooterAction(
            label: 'Log out',
            icon: LucideIcons.logOut,
            collapsed: collapsed,
            destructive: true,
            onPressed: logOut,
          ),
        ],
      ),
    );
  }

  Widget buildProfilePrompt(BuildContext context) {
    final shad = ShadTheme.of(context);

    if (collapsed) {
      return Semantics(
        button: true,
        label: 'Complete your profile',
        child: ShadTooltip(
          builder: (context) => const Text('Complete your profile'),
          child: Material(
            color: shad.colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.goNamed('settings'),
              hoverColor: shad.colorScheme.primary.withValues(alpha: 0.16),
              child: SizedBox(
                width: 32,
                height: 32,
                child: Icon(
                  LucideIcons.userRoundPen,
                  size: UIConstants.iconSm,
                  color: shad.colorScheme.primary,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Material(
      color: shad.colorScheme.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.goNamed('settings'),
        hoverColor: shad.colorScheme.primary.withValues(alpha: 0.12),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Icon(
                LucideIcons.userRoundPen,
                size: UIConstants.iconSm,
                color: shad.colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Complete your profile',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: shad.textTheme.small.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                LucideIcons.chevronRight,
                size: 14,
                color: shad.colorScheme.mutedForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Account identity: avatar only when collapsed, name and email when expanded.
class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.collapsed,
    required this.profile,
    required this.name,
    required this.initial,
    required this.avatarSeed,
  });

  final bool collapsed;
  final ProfileData? profile;
  final String name;
  final String initial;
  final String avatarSeed;

  @override
  Widget build(BuildContext context) {
    final shad = ShadTheme.of(context);
    final user = profile;

    if (collapsed) {
      return Center(
        child: UserAvatar(seed: avatarSeed, initial: initial, size: 32),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        UserAvatar(seed: avatarSeed, initial: initial, size: 40),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: shad.textTheme.small.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (user != null)
              Text(
                user.email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: shad.textTheme.muted.copyWith(fontSize: 12),
              ),
          ],
        ),
      ],
    );
  }
}

/// A footer action: icon-only when collapsed, icon plus label when expanded.
class _FooterAction extends StatelessWidget {
  const _FooterAction({
    required this.label,
    required this.icon,
    required this.collapsed,
    required this.onPressed,
    this.trailing,
    this.selected = false,
    this.destructive = false,
    this.showDot = false,
  });

  final String label;
  final IconData icon;
  final bool collapsed;
  final VoidCallback onPressed;
  final Widget? trailing;
  final bool selected;
  final bool destructive;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final shad = ShadTheme.of(context);
    final color = destructive
        ? shad.colorScheme.destructive
        : selected
        ? shad.colorScheme.primary
        : collapsed
        ? shad.colorScheme.mutedForeground
        : shad.colorScheme.foreground;
    final dot = Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        color: shad.colorScheme.destructive,
        shape: BoxShape.circle,
        border: Border.all(color: shad.colorScheme.background, width: 1),
      ),
    );

    if (collapsed) {
      final glyph = Icon(icon, size: UIConstants.iconSm, color: color);
      return Semantics(
        button: true,
        label: label,
        child: ShadIconButton.ghost(
          onPressed: onPressed,
          width: 32,
          height: 32,
          foregroundColor: color,
          icon: showDot
              ? Stack(
                  clipBehavior: Clip.none,
                  children: [
                    glyph,
                    Positioned(right: -2, top: -2, child: dot),
                  ],
                )
              : glyph,
        ),
      );
    }

    final glyph = Icon(icon, size: 14, color: color);
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(6),
      hoverColor: shad.colorScheme.accent.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          children: [
            showDot
                ? Stack(
                    clipBehavior: Clip.none,
                    children: [
                      glyph,
                      Positioned(right: -2, top: -2, child: dot),
                    ],
                  )
                : glyph,
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: shad.textTheme.small.copyWith(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: color,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
