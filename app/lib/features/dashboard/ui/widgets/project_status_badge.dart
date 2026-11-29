import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/theme/color_scheme.dart';

/// Small status label for a project card.
///
/// Maps known server statuses to consistent tones; unknown values fall back to
/// the raw status so we never hide information.
class ProjectStatusBadge extends StatelessWidget {
  const ProjectStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final label = status.trim().isEmpty
        ? 'unknown'
        : status.trim().toLowerCase();

    final (Color fg, Color bg) = switch (label) {
      'draft' => (colors.mutedForeground, colors.muted),
      'active' => (colors.primary, colors.brandSurface),
      'completed' => (colors.mutedForeground, colors.muted),
      _ => (colors.mutedForeground, colors.muted),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: fg,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
