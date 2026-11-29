import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Circular identity chip for the signed-in user.
///
/// Once [displayName] has a value, the avatar is a deterministic DiceBear glyph
/// seeded by that name. Before that it is a person icon.
///
/// Deliberately knows nothing about providers — callers pass the identity they
/// want shown. The header, the shell's footer and the account screen all reuse
/// it.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.displayName,
    this.onTap,
    this.size = 32,
  });

  /// Used as the DiceBear seed. Only a filled-in display name counts; first and
  /// last names and the email address do not.
  final String displayName;

  /// When null there is no tap target and no ripple.
  final VoidCallback? onTap;

  final double size;

  String? get _src {
    final seed = displayName.trim();
    if (seed.isEmpty) return null;

    return Uri.https('api.dicebear.com', '11.x/glyphs/svg', <String, String>{
      'seed': seed,
    }).toString();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    final avatar = ShadAvatar(
      _src,
      placeholder: Icon(
        LucideIcons.user,
        size: size / 2,
        color: colors.mutedForeground,
      ),
      size: Size.square(size),
      shape: CircleBorder(side: BorderSide(color: colors.border)),
      backgroundColor: colors.card,
      fit: BoxFit.cover,
    );

    if (onTap == null) return avatar;

    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: avatar,
    );
  }
}
