import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/providers/theme_provider.dart';

/// Light / Dark / System, with a check on the active mode.
class AppearanceMenu extends ConsumerWidget {
  const AppearanceMenu({super.key, required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shad = ShadTheme.of(context);
    final current = ref.watch(themeModeProvider);

    const options = [
      (ThemeMode.light, 'Light', LucideIcons.sun),
      (ThemeMode.dark, 'Dark', LucideIcons.moon),
      (ThemeMode.system, 'System', LucideIcons.monitor),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (mode, label, icon) in options)
          InkWell(
            onTap: () {
              onClose();
              ref.read(themeModeProvider.notifier).setThemeMode(mode);
            },
            borderRadius: BorderRadius.circular(6),
            hoverColor: shad.colorScheme.accent.withValues(alpha: 0.35),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  Icon(icon, size: 14, color: shad.colorScheme.mutedForeground),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      style: shad.textTheme.small.copyWith(fontSize: 14),
                    ),
                  ),
                  if (mode == current)
                    Icon(
                      LucideIcons.check,
                      size: 14,
                      color: shad.colorScheme.primary,
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
