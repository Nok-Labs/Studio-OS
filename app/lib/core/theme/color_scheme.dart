import 'package:flutter/widgets.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// The app's single colour scheme: a neutral surface with an indigo brand
/// accent.
///
/// Surfaces stay grey so content — cards, lists, status badges — owns the
/// attention; the accent is reserved for actions and focus. Keeping brand
/// out of `accent` matters: shadcn's `accent` slot is the hover surface, not
/// a brand colour.
@immutable
class Studio extends ShadColorScheme {
  const Studio({
    required super.background,
    required super.foreground,
    required super.card,
    required super.cardForeground,
    required super.popover,
    required super.popoverForeground,
    required super.primary,
    required super.primaryForeground,
    required super.secondary,
    required super.secondaryForeground,
    required super.muted,
    required super.mutedForeground,
    required super.accent,
    required super.accentForeground,
    required super.destructive,
    required super.destructiveForeground,
    required super.border,
    required super.input,
    required super.ring,
    required super.selection,
    super.custom,
  });

  const Studio.light({
    super.background = const Color(0xFFFFFFFF),
    super.foreground = const Color(0xFF030712),
    super.card = const Color(0xFFFFFFFF),
    super.cardForeground = const Color(0xFF030712),
    super.popover = const Color(0xFFFFFFFF),
    super.popoverForeground = const Color(0xFF030712),
    // indigo-600: dark enough for white text, distinct from success green.
    super.primary = const Color(0xFF4F46E5),
    super.primaryForeground = const Color(0xFFFFFFFF),
    super.secondary = const Color(0xFFF3F4F6),
    super.secondaryForeground = const Color(0xFF111827),
    super.muted = const Color(0xFFF3F4F6),
    super.mutedForeground = const Color(0xFF6B7280),
    super.accent = const Color(0xFFF3F4F6),
    super.accentForeground = const Color(0xFF111827),
    super.destructive = const Color(0xFFEF4444),
    super.destructiveForeground = const Color(0xFFF9FAFB),
    super.border = const Color(0xFFE5E7EB),
    super.input = const Color(0xFFE5E7EB),
    super.ring = const Color(0xFF4F46E5),
    super.selection = const Color(0xFFC7D2FE),
    super.custom = const {
      'brandSurface': Color(0xFFEEF2FF),
      'success': Color(0xFF16A34A),
      'successSurface': Color(0xFFDCF5E5),
      'warning': Color(0xFFA8650A),
      'warningSurface': Color(0xFFFBEFD3),
      'destructiveSurface': Color(0xFFFDE7E7),
    },
  });

  const Studio.dark({
    super.background = const Color(0xFF111113),
    super.foreground = const Color(0xFFFAFAFA),
    super.card = const Color(0xFF161618),
    super.cardForeground = const Color(0xFFFAFAFA),
    super.popover = const Color(0xFF1A1A1D),
    super.popoverForeground = const Color(0xFFFAFAFA),
    // indigo-400 with indigo-950 text: light enough to read on a dark surface
    // without glowing like a neon sign.
    super.primary = const Color(0xFF818CF8),
    super.primaryForeground = const Color(0xFF1E1B4B),
    super.secondary = const Color(0xFF232326),
    super.secondaryForeground = const Color(0xFFFAFAFA),
    super.muted = const Color(0xFF1B1B1E),
    super.mutedForeground = const Color(0xFFA1A1AA),
    super.accent = const Color(0xFF26262A),
    super.accentForeground = const Color(0xFFFAFAFA),
    super.destructive = const Color(0xFFEF4444),
    super.destructiveForeground = const Color(0xFFFAFAFA),
    super.border = const Color(0xFF27272A),
    super.input = const Color(0xFF303034),
    super.ring = const Color(0xFF6366F1),
    super.selection = const Color(0xFF3730A3),
    super.custom = const {
      'brandSurface': Color(0xFF1E1B4B),
      'success': Color(0xFF4ADE80),
      'successSurface': Color(0xFF122419),
      'warning': Color(0xFFFBBF24),
      'warningSurface': Color(0xFF2A2110),
      'destructiveSurface': Color(0xFF2D1618),
    },
  });
}

/// Brand and status colours, read from [ShadColorScheme.custom].
/// Usage: `ShadTheme.of(context).colorScheme.success`
extension StudioStatusColors on ShadColorScheme {
  /// Tinted surface for brand-tinted chips and highlights.
  Color get brandSurface => custom['brandSurface']!;
  Color get success => custom['success']!;
  Color get successSurface => custom['successSurface']!;
  Color get warning => custom['warning']!;
  Color get warningSurface => custom['warningSurface']!;
  Color get destructiveSurface => custom['destructiveSurface']!;
}
