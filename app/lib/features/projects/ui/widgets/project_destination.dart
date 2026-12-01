import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

/// One destination in the project workspace. Index order matches the shell's
/// branches.
class ProjectDestination {
  const ProjectDestination(this.icon, this.label, this.routeName);

  final IconData icon;
  final String label;
  final String routeName;
}

const projectDestinations = [
  ProjectDestination(LucideIcons.layoutDashboard, 'Overview', 'project'),
  ProjectDestination(LucideIcons.squareCheck, 'Tasks', 'projectTasks'),
  ProjectDestination(LucideIcons.users, 'Team', 'projectTeam'),
  ProjectDestination(LucideIcons.settings, 'Settings', 'projectSettings'),
];
