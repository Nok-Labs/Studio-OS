import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Circular identity chip for the signed-in user.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.displayName,
    this.onTap,
    this.size = 32,
  });

  final String displayName;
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
    final src = _src;

    final fallback = Center(
      child: Icon(
        LucideIcons.user,
        size: size / 2,
        color: colors.mutedForeground,
      ),
    );

    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.card,
        border: Border.all(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: src != null
          ? SvgPicture.network(
              src,
              width: size,
              height: size,
              fit: BoxFit.cover,
              placeholderBuilder: (_) => fallback,
              errorBuilder: (_, _, _) => fallback,
            )
          : fallback,
    );

    if (onTap == null) return avatar;

    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: avatar,
    );
  }
}
