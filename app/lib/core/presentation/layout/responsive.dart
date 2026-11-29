import 'package:studio_os/core/presentation/layout/window_size.dart';

/// Spacing tokens that breathe with the window.
///
/// Only three values vary. Everything *inside* a component — card padding,
/// field gaps, icon sizes — stays on the fixed `UIConstants` scale, so
/// components don't deform as the window grows. Only what sits *between*
/// components scales.
class Insets {
  const Insets({
    required this.page,
    required this.stack,
    required this.section,
  });

  /// Gutter between content and the window edge.
  final double page;

  /// Gap between peers: cards in a list/grid, fields in a form.
  final double stack;

  /// Gap between blocks: header, empty state, list.
  final double section;

  static Insets of(WindowSize size) {
    return switch (size) {
      WindowSize.compact => const Insets(page: 16, stack: 12, section: 24),
      WindowSize.medium => const Insets(page: 24, stack: 16, section: 32),
      WindowSize.expanded => const Insets(page: 32, stack: 16, section: 40),
      WindowSize.large => const Insets(page: 40, stack: 24, section: 48),
    };
  }
}
