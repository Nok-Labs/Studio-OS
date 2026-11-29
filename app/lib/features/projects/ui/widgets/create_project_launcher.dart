import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/features/projects/ui/widgets/create_project_form.dart';

/// Opens the "New project" form in a standard modal dialog.
Future<void> openCreateProject(BuildContext context) {
  return showShadDialog<void>(
    context: context,
    builder: (context) => ShadDialog(
      title: const Text('New project'),
      constraints: const BoxConstraints(maxWidth: 420),
      child: CreateProjectForm(onCreated: (ctx) => Navigator.of(ctx).pop()),
    ),
  );
}
