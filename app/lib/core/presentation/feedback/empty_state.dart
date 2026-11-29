import 'package:flutter/material.dart';
import 'package:studio_os/core/constants/constants.dart';

/// "Nothing here yet" block: a mark, a headline, one line of copy, and
/// an optional action.
///
/// Use [EmptyState.icon] for standard inline empty states or
/// [EmptyState.illustration] when real artwork is provided.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.icon,
    this.illustration,
    required this.title,
    required this.message,
    this.action,
    this.padding = EdgeInsets.zero,
  }) : assert(
         icon != null || illustration != null,
         'EmptyState needs an icon or an illustration',
       );

  const EmptyState.icon({
    super.key,
    required IconData this.icon,
    required this.title,
    required this.message,
    this.action,
    this.padding = EdgeInsets.zero,
  }) : illustration = null;

  const EmptyState.illustration({
    super.key,
    required Widget this.illustration,
    required this.title,
    required this.message,
    this.action,
    this.padding = EdgeInsets.zero,
  }) : icon = null;

  final IconData? icon;

  /// Replaces the icon circle when the state has real artwork.
  final Widget? illustration;

  final String title;
  final String message;

  /// Optional call to action, rendered under the copy.
  final Widget? action;

  /// Optional outer padding. Defaults to [EdgeInsets.zero] so parents own layout.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: padding,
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
    );
  }
}
