import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// Small status label for a project card.
///
/// Maps known server statuses to consistent badge variants; unknown values fall
/// back to the raw status so we never hide information.
class ProjectStatusBadge extends StatelessWidget {
  const ProjectStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final label = status.trim().isEmpty
        ? 'unknown'
        : status.trim().toLowerCase();
    final text = Text(label.toUpperCase());

    return switch (label) {
      'active' => ShadBadge(child: text),
      'completed' => ShadBadge.outline(child: text),
      'draft' || _ => ShadBadge.secondary(child: text),
    };
  }
}
