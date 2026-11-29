import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';

/// Placeholder blocks shown while the first page of projects loads.
///
/// Same shape as the real list — three cards at the list's own height — so the
/// content doesn't jump when data arrives.
class ProjectsSkeleton extends StatelessWidget {
  const ProjectsSkeleton({super.key, required this.insets});

  final Insets insets;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        insets.page,
        insets.section,
        insets.page,
        insets.section,
      ),
      sliver: SliverList.separated(
        itemCount: 3,
        separatorBuilder: (_, _) => SizedBox(height: insets.stack),
        itemBuilder: (_, _) => Container(
          height: 96,
          decoration: BoxDecoration(
            color: colors.muted,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
