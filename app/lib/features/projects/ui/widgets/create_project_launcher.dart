import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/features/projects/ui/widgets/create_project_form.dart';

/// Opens the "New project" form as a centered, blurred dialog at every width.
///
/// The blur lives on the route transition so the dashboard stays visible but
/// quiet behind it. A sheet was considered; the dialog keeps one presentation
/// across breakpoints.
Future<void> openCreateProject(BuildContext context) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (dialogContext, _, _) {
      return SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.only(
              left: UIConstants.md,
              right: UIConstants.md,
              bottom: MediaQuery.viewInsetsOf(dialogContext).bottom,
            ),
            child: ShadDialog(
              title: const Text('New project'),
              constraints: const BoxConstraints(maxWidth: 420),
              child: CreateProjectForm(
                onCreated: (ctx) => Navigator.of(ctx).pop(),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final blur = 6 * curved.value;
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
            child: child,
          ),
        ),
      );
    },
  );
}
