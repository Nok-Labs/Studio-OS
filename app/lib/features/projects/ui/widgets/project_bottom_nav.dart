import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/features/projects/ui/widgets/project_destination.dart';

/// Compact bottom navigation for the project workspace.
class ProjectBottomNav extends StatelessWidget {
  const ProjectBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelected,
      backgroundColor: colors.background,
      indicatorColor: colors.muted,
      surfaceTintColor: Colors.transparent,
      destinations: [
        for (final destination in projectDestinations)
          NavigationDestination(
            icon: Icon(destination.icon),
            label: destination.label,
          ),
      ],
    );
  }
}
