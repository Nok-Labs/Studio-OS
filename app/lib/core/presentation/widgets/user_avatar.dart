import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Round account image from DiceBear, cached after the first load.
///
/// DiceBear serves SVG by default; requesting the PNG variant keeps the
/// standard image cache and avoids an SVG decoder just for an avatar.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.seed,
    required this.initial,
    required this.size,
  });

  final String seed;
  final String initial;
  final double size;

  @override
  Widget build(BuildContext context) {
    final shad = ShadTheme.of(context);
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: shad.colorScheme.muted,
      child: Text(
        initial,
        style: shad.textTheme.small.copyWith(
          fontSize: size * 0.38,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    return ClipOval(
      child: CachedNetworkImage(
        imageUrl:
            'https://api.dicebear.com/11.x/glyphs/png'
            '?seed=${Uri.encodeQueryComponent(seed)}'
            '&size=${(size * 3).round()}',
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (context, url) => fallback,
        errorWidget: (context, url, error) => fallback,
      ),
    );
  }
}
