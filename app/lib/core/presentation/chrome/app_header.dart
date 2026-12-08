import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/identity/user_menu.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';
import 'package:studio_os/core/presentation/layout/window_size.dart';
import 'package:studio_os/core/providers/theme_provider.dart';
import 'package:studio_os/core/utils/initials.dart';
import 'package:studio_os/features/auth/controllers/session_controller.dart';
import 'package:studio_os/features/auth/ui/profile/controllers/profile_controller.dart';

/// Universal top application header: brand wordmark on the left (taps to home),
/// optional search in the center, and account menu on the right.
class AppHeader extends ConsumerWidget {
  const AppHeader({
    super.key,
    required this.size,
    required this.insets,
    this.search,
    this.onMenu,
  });

  final WindowSize size;
  final Insets insets;
  final Widget? search;
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    final profile = ref.watch(profileProvider).value;
    final displayName = profile?.displayName?.trim() ?? '';
    final name = profile == null ? 'Your account' : displayNameOf(profile);
    final email = profile?.email ?? '';
    final themeMode = ref.watch(themeModeProvider);

    final barHeight = size == WindowSize.compact ? 56.0 : 64.0;

    return SizedBox(
      height: barHeight,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: insets.page),
        child: Row(
          children: [
            if (onMenu != null)
              IconButton(
                tooltip: 'Open navigation',
                onPressed: onMenu,
                icon: const Icon(LucideIcons.menu, size: UIConstants.iconMd),
              ),
            Semantics(
              button: true,
              label: 'Studio OS home',
              child: InkWell(
                onTap: () => context.goNamed('dashboard'),
                mouseCursor: SystemMouseCursors.click,
                borderRadius: BorderRadius.circular(UIConstants.sm),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: UIConstants.sm),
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
            ),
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
            UserMenu(
              displayName: displayName,
              name: name,
              email: email,
              themeMode: themeMode,
              onThemeModeChanged: (mode) =>
                  ref.read(themeModeProvider.notifier).setThemeMode(mode),
              onSettings: () => context.goNamed('settings'),
              onLogOut: () async {
                try {
                  await ref.read(sessionProvider.notifier).logOut();
                } catch (_) {}
                if (context.mounted) context.goNamed('login');
              },
            ),
          ],
        ),
      ),
    );
  }
}
