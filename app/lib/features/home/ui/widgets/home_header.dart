import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/features/auth/data/models/profile.dart';
import 'package:studio_os/features/home/utils/home_format.dart';

/// Greeting and date on the left, the primary create action on the right.
///
/// Phone drops this row entirely; the create action moves into the shell's
/// app bar instead.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.profile,
    required this.onNewProject,
  });

  final ProfileData? profile;
  final VoidCallback onNewProject;

  @override
  Widget build(BuildContext context) {
    final shad = ShadTheme.of(context);
    final now = DateTime.now();
    final user = profile;
    final name = user == null ? 'there' : firstNameOf(user);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        UIConstants.xl,
        UIConstants.lg,
        UIConstants.xl,
        UIConstants.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${greetingFor(now)}, $name',
                  style: shad.textTheme.h3.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: UIConstants.xs),
                Text(
                  fullDate(now),
                  style: shad.textTheme.muted.copyWith(fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(width: UIConstants.md),
          ShadButton.outline(
            size: ShadButtonSize.sm,
            leading: const Icon(LucideIcons.plus, size: 16),
            onPressed: onNewProject,
            child: const Text('New project'),
          ),
        ],
      ),
    );
  }
}
