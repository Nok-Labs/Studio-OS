import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Square project image from DiceBear, cached after the first load.
///
/// The PNG variant keeps the standard image cache and avoids an SVG decoder.
class ProjectAvatar extends StatelessWidget {
  const ProjectAvatar({
    super.key,
    required this.seed,
    required this.initial,
    required this.size,
    this.radius = 8,
  });

  final String seed;
  final String initial;
  final double size;
  final double radius;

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

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CachedNetworkImage(
        imageUrl:
            'https://api.dicebear.com/11.x/slice/png'
            '?&borderRadius=50&seed=${Uri.encodeQueryComponent(seed)}'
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
