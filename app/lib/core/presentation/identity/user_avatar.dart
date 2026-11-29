import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Circular identity chip for the signed-in user: initials, or a person icon
/// when there is no name yet.
///
/// Deliberately knows nothing about providers — callers pass [initials]. The
/// header, the shell's footer and the account screen all reuse it.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    this.onTap,
    this.size = 32,
  });

  final String initials;

  /// When null there is no tap target and no ripple.
  final VoidCallback? onTap;

  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    final avatar = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.card,
        shape: BoxShape.circle,
        border: Border.all(color: colors.border),
      ),
      child: initials.isEmpty
          ? Icon(
              LucideIcons.user,
              size: size / 2,
              color: colors.mutedForeground,
            )
          : Text(
              initials,
              style: theme.textTheme.labelSmall?.copyWith(
                // Scales with the chip: 32 reads at 11.5, 36 at 13.
                fontSize: size * 0.36,
                color: colors.foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
    );

    if (onTap == null) return avatar;

    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: avatar,
    );
  }
}
