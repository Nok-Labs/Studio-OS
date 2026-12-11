import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/shell/app_shell.dart';

/// Temporary mount so the shell can be exercised before the real screens land.
class ShellPlaceholderScreen extends StatelessWidget {
  const ShellPlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final shad = ShadTheme.of(context);

    return AppShell(
      child: ColoredBox(
        color: shad.colorScheme.background,
        child: Padding(
          padding: const EdgeInsets.all(UIConstants.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: shad.textTheme.h3.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: UIConstants.sm),
              Text(
                'Placeholder. The screen lands in a later slice.',
                style: shad.textTheme.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
