import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/chrome/app_header.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';
import 'package:studio_os/core/presentation/layout/window_size.dart';
import 'package:studio_os/core/theme/color_scheme.dart';

/// Settings screen.
///
/// Wide screens render a settings-local rail beside the section. Compact
/// screens render the section directly. The top chrome ([AppHeader]) carries
/// the brand wordmark which navigates back to home on tap.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.sectionContent});

  final Widget sectionContent;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = windowSizeFor(constraints.maxWidth);
        final isCompact = size == WindowSize.compact;
        final insets = Insets.of(size);

        return Scaffold(
          backgroundColor: colors.background,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                AppHeader(size: size, insets: insets),
                Divider(height: 1, color: colors.border),
                Expanded(
                  child: isCompact
                      ? SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(
                            insets.page,
                            insets.section,
                            insets.page,
                            insets.section +
                                MediaQuery.paddingOf(context).bottom,
                          ),
                          child: sectionContent,
                        )
                      : Row(
                          children: [
                            const _SettingsRail(),
                            Expanded(
                              child: SingleChildScrollView(
                                padding: EdgeInsets.fromLTRB(
                                  insets.section,
                                  insets.section,
                                  insets.section,
                                  insets.section +
                                      MediaQuery.paddingOf(context).bottom,
                                ),
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 560,
                                    ),
                                    child: sectionContent,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SettingsRail extends StatelessWidget {
  const _SettingsRail();

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Container(
      width: 200,
      decoration: BoxDecoration(
        color: colors.muted.withValues(alpha: 0.25),
        border: Border(right: BorderSide(color: colors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              UIConstants.md,
              UIConstants.md,
              UIConstants.md,
              UIConstants.sm,
            ),
            child: Text(
              'SETTINGS',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.mutedForeground,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
              ),
            ),
          ),
          Semantics(
            selected: true,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: UIConstants.sm),
              decoration: BoxDecoration(
                color: colors.brandSurface,
                borderRadius: BorderRadius.circular(UIConstants.sm),
              ),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(UIConstants.sm),
                    child: Icon(
                      LucideIcons.userRound,
                      size: 18,
                      color: colors.primary,
                    ),
                  ),
                  Text(
                    'Profile',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
