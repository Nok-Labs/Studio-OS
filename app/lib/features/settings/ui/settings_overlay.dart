import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Route-driven settings pane for wide screens.
///
/// The dashboard stays mounted underneath; this widget only draws the scrim,
/// animates the pane in from the right, and keeps keyboard focus inside it.
class SettingsOverlay extends StatelessWidget {
  const SettingsOverlay({
    super.key,
    required this.child,
    required this.onClose,
  });

  final Widget child;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final paneWidth = math.min(constraints.maxWidth * 0.66, 720.0);

        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          builder: (context, progress, _) {
            return Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: Semantics(
                    button: true,
                    label: 'Close settings',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onClose,
                      child: ColoredBox(
                        color: Color.fromRGBO(0, 0, 0, 0.35 * progress),
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Transform.translate(
                    offset: Offset((1 - progress) * constraints.maxWidth, 0),
                    child: Opacity(
                      opacity: progress,
                      child: SizedBox(
                        width: paneWidth,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.background,
                            border: Border(
                              left: BorderSide(color: colors.border),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: colors.foreground.withValues(
                                  alpha: 0.12,
                                ),
                                blurRadius: 24,
                              ),
                            ],
                          ),
                          child: Focus(
                            autofocus: true,
                            onKeyEvent: (node, event) {
                              if (event is KeyDownEvent &&
                                  event.logicalKey ==
                                      LogicalKeyboardKey.escape) {
                                onClose();
                                return KeyEventResult.handled;
                              }
                              return KeyEventResult.ignored;
                            },
                            child: FocusScope(
                              autofocus: true,
                              child: FocusTraversalGroup(
                                policy: OrderedTraversalPolicy(),
                                child: child,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
