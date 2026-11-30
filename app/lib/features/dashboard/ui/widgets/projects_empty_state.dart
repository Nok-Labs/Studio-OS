import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/feedback/empty_state.dart';
import 'package:studio_os/core/presentation/feedback/state_illustration.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';

/// First-run block: say what a project is, then get one created.
///
/// [alignment] places the block — upper third on phones, where dead-centre
/// reads like a splash screen and sits away from the thumb; true centre from
/// medium up, where there is room to breathe.
class ProjectsEmptyState extends StatelessWidget {
  const ProjectsEmptyState({
    super.key,
    required this.insets,
    required this.alignment,
    required this.onCreate,
    this.footer,
  });

  final Insets insets;
  final Alignment alignment;
  final VoidCallback onCreate;

  /// Optional block under the CTA — the profile prompt card lands here.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: insets.page),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              EmptyState(
                illustration: const StateIllustration(name: 'empty', size: 280),
                title: 'Start your first project',
                message:
                    'Projects hold the tasks and the people working on them.',
                action: ShadButton(
                  onPressed: onCreate,
                  child: const Text('Create project'),
                ),
              ),
              if (footer != null) ...[
                const SizedBox(height: UIConstants.xl),
                footer!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
