import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/theme/color_scheme.dart';

/// Temporary mobile navigation. The phone never shows a fixed rail: this
/// drawer opens from the header, sits over a scrim, and closes on selection.
enum AppDestination { myTasks, projects, settings }

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.current});

  final AppDestination current;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Drawer(
      backgroundColor: colors.card,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(UIConstants.md),
              child: Row(
                children: [
                  Text(
                    'STUDIO OS',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: colors.foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Close navigation',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(LucideIcons.x, size: UIConstants.iconMd),
                  ),
                ],
              ),
            ),
            for (final destination in AppDestination.values)
              _Destination(
                destination: destination,
                selected: destination == current,
                onTap: () {
                  Navigator.of(context).pop();
                  context.goNamed(_routeFor(destination));
                },
              ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  String _routeFor(AppDestination destination) => switch (destination) {
    AppDestination.myTasks => 'dashboard',
    AppDestination.projects => 'projects',
    AppDestination.settings => 'settings',
  };
}

class _Destination extends StatelessWidget {
  const _Destination({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final AppDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final foreground = selected ? colors.primary : colors.mutedForeground;
    final icon = switch (destination) {
      AppDestination.myTasks => LucideIcons.listTodo,
      AppDestination.projects => LucideIcons.folder,
      AppDestination.settings => LucideIcons.settings,
    };
    final label = switch (destination) {
      AppDestination.myTasks => 'My tasks',
      AppDestination.projects => 'Projects',
      AppDestination.settings => 'Settings',
    };

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: UIConstants.touchTarget,
          padding: const EdgeInsets.symmetric(horizontal: UIConstants.md),
          color: selected ? colors.brandSurface : Colors.transparent,
          child: Row(
            children: [
              Icon(icon, size: UIConstants.iconSm, color: foreground),
              const SizedBox(width: UIConstants.md),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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
