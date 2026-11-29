import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';
import 'package:studio_os/core/presentation/layout/window_size.dart';
import 'package:studio_os/core/theme/color_scheme.dart';

const double _headerHeight = 52;
const double _railWidth = 200;
const double _contentMaxWidth = 560;

/// Settings surface.
///
/// Wide screens render a settings-local rail beside the section. Compact
/// screens render the section directly. The shell owns the wide pane; this
/// screen only owns its own header and content layout.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.sectionContent,
    this.compact = false,
    this.onClose,
  });

  final Widget sectionContent;
  final bool compact;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact =
            compact ||
            windowSizeFor(constraints.maxWidth) == WindowSize.compact;
        final insets = Insets.of(
          isCompact ? WindowSize.compact : WindowSize.medium,
        );
        final close = onClose ?? () => closeSettings(context);

        return Scaffold(
          backgroundColor: colors.background,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                SizedBox(
                  height: _headerHeight,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: insets.page),
                    child: Row(
                      children: [
                        ShadTooltip(
                          builder: (context) =>
                              Text(isCompact ? 'Back' : 'Close settings'),
                          child: ShadIconButton.ghost(
                            width: 32,
                            height: 32,
                            iconSize: 18,
                            icon: Icon(
                              isCompact ? LucideIcons.arrowLeft : LucideIcons.x,
                            ),
                            onPressed: close,
                          ),
                        ),
                        SizedBox(width: insets.stack),
                        Text('Settings', style: theme.textTheme.titleMedium),
                      ],
                    ),
                  ),
                ),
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
                                      maxWidth: _contentMaxWidth,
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
      width: _railWidth,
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

/// Closes settings without stranding a deep link at a dead end.
void closeSettings(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.goNamed('dashboard');
  }
}
