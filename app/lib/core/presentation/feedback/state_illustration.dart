import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// A full-colour state illustration, swapped by brightness.
///
/// The art is decorative: the headline and message next to it carry the
/// meaning, so it stays out of the semantics tree.
class StateIllustration extends StatelessWidget {
  const StateIllustration({super.key, required this.name, this.size = 240});

  /// Base file name under `assets/svgs/states/`. The light and dark variants
  /// are `<name>_light.svg` and `<name>_dark.svg`.
  final String name;

  /// Square edge in logical pixels.
  final double size;

  @override
  Widget build(BuildContext context) {
    final variant = Theme.of(context).brightness == Brightness.dark
        ? 'dark'
        : 'light';

    return SvgPicture.asset(
      'assets/svgs/states/${name}_$variant.svg',
      width: size,
      height: size,
      excludeFromSemantics: true,
    );
  }
}
