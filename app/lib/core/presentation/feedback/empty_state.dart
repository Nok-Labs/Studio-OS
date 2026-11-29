import 'package:flutter/material.dart';
import 'package:studio_os/core/constants/constants.dart';

/// Centred "nothing here yet" block: a mark, a headline, one line of copy and
/// an optional action.
///
/// The mark is either a small outlined [icon] or a full-colour [illustration];
/// pass one, not both.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.icon,
    this.illustration,
    required this.title,
    required this.message,
    this.action,
  }) : assert(
         icon != null || illustration != null,
         'EmptyState needs an icon or an illustration',
       );

  final IconData? icon;

  /// Replaces the icon circle when the state has real artwork.
  final Widget? illustration;

  final String title;
  final String message;

  /// Optional call to action, rendered under the copy.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: UIConstants.lg,
          vertical: UIConstants.xxl,
        ),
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
                  color: colors.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: colors.onSurfaceVariant),
              ),
            const SizedBox(height: UIConstants.lg),

            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: UIConstants.sm),

            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: UIConstants.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
