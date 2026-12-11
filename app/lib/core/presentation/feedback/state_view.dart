import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';

/// Full-body empty, error, or not-found state.
///
/// Pass an [illustration] for real artwork, or an [icon] for a simple mark.
/// The copy is [title] plus optional [message]. [onRetry] adds a secondary
/// "Try again" button; [ctaLabel] and [onCta] add the primary action.
class StateView extends StatelessWidget {
  const StateView({
    super.key,
    this.illustration,
    this.icon,
    required this.title,
    this.message,
    this.onRetry,
    this.ctaLabel,
    this.onCta,
  }) : assert(
         illustration != null || icon != null,
         'StateView needs an illustration or an icon.',
       ),
       assert(
         (ctaLabel == null) == (onCta == null),
         'StateView needs both ctaLabel and onCta, or neither.',
       );

  final Widget? illustration;
  final IconData? icon;
  final String title;
  final String? message;
  final VoidCallback? onRetry;
  final String? ctaLabel;
  final VoidCallback? onCta;

  @override
  Widget build(BuildContext context) {
    final shad = ShadTheme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final minHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight - UIConstants.lg * 2
            : 0.0;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(UIConstants.lg),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (illustration != null)
                      illustration!
                    else
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: shad.colorScheme.muted,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          icon,
                          size: 32,
                          color: shad.colorScheme.mutedForeground,
                        ),
                      ),
                    const SizedBox(height: UIConstants.lg),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: shad.textTheme.h3.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: shad.colorScheme.foreground,
                      ),
                    ),
                    if (message != null) ...[
                      const SizedBox(height: UIConstants.sm),
                      Text(
                        message!,
                        textAlign: TextAlign.center,
                        style: shad.textTheme.muted.copyWith(
                          fontSize: 14,
                          color: shad.colorScheme.mutedForeground,
                        ),
                      ),
                    ],
                    if (onRetry != null || onCta != null) ...[
                      const SizedBox(height: UIConstants.lg),
                      Wrap(
                        spacing: UIConstants.sm,
                        runSpacing: UIConstants.sm,
                        alignment: WrapAlignment.center,
                        children: [
                          if (onRetry != null)
                            ShadButton.outline(
                              onPressed: onRetry,
                              child: const Text('Try again'),
                            ),
                          if (onCta != null)
                            ShadButton(
                              onPressed: onCta,
                              child: Text(ctaLabel!),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
