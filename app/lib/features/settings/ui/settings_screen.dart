import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/chrome/app_header.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';
import 'package:studio_os/core/presentation/layout/window_size.dart';
import 'package:studio_os/core/theme/color_scheme.dart';
import 'package:studio_os/core/utils/initials.dart';
import 'package:studio_os/features/auth/ui/profile/controllers/profile_controller.dart';
// import 'package:studio_os/features/settings/ui/sections/active_sessions_section.dart';
// import 'package:studio_os/features/settings/ui/sections/authentication_section.dart';
import 'package:studio_os/features/settings/ui/sections/general_section.dart';
// import 'package:studio_os/features/settings/ui/sections/notifications_section.dart';

enum SettingsSectionType {
  general,
  // notifications,
  // authentication,
  // activeSessions,
}

/// Settings screen implementing Option A using flutter_hooks and hooks_riverpod:
/// left vertical rail on desktop, segmented tabs on mobile, and unified AppHeader.
class SettingsScreen extends HookConsumerWidget {
  const SettingsScreen({
    super.key,
    this.initialSection = SettingsSectionType.general,
    this.sectionContent,
  });

  final SettingsSectionType initialSection;
  final Widget? sectionContent;

  Widget _contentFor(SettingsSectionType type) {
    if (sectionContent != null && type == initialSection) {
      return sectionContent!;
    }
    return switch (type) {
      SettingsSectionType.general => const GeneralSection(),
      // SettingsSectionType.notifications => const NotificationsSection(),
      // SettingsSectionType.authentication => const AuthenticationSection(),
      // SettingsSectionType.activeSessions => const ActiveSessionsSection(),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = useState<SettingsSectionType>(initialSection);
    final colors = ShadTheme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = windowSizeFor(constraints.maxWidth);
        final isCompact = size == WindowSize.compact;
        final insets = Insets.of(size);

        return Scaffold(
          backgroundColor: colors.background,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                AppHeader(size: size, insets: insets),
                Divider(height: 1, color: colors.border),
                Expanded(
                  child: isCompact
                      ? _buildCompactLayout(context, insets, selected)
                      : _buildWideLayout(context, insets, selected),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCompactLayout(
    BuildContext context,
    Insets insets,
    ValueNotifier<SettingsSectionType> selected,
  ) {
    final colors = ShadTheme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        insets.page,
        insets.section,
        insets.page,
        insets.section + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: colors.muted,
                borderRadius: BorderRadius.circular(UIConstants.sm),
              ),
              child: Row(
                children: [
                  _CompactTabItem(
                    label: 'General',
                    selected: selected.value == SettingsSectionType.general,
                    onTap: () => selected.value = SettingsSectionType.general,
                  ),
                  // Future sections (uncomment when backend features exist):
                  // _CompactTabItem(
                  //   label: 'Notifications',
                  //   selected: selected.value == SettingsSectionType.notifications,
                  //   onTap: () => selected.value = SettingsSectionType.notifications,
                  // ),
                  // _CompactTabItem(
                  //   label: 'Authentication',
                  //   selected: selected.value == SettingsSectionType.authentication,
                  //   onTap: () => selected.value = SettingsSectionType.authentication,
                  // ),
                  // _CompactTabItem(
                  //   label: 'Active sessions',
                  //   selected: selected.value == SettingsSectionType.activeSessions,
                  //   onTap: () => selected.value = SettingsSectionType.activeSessions,
                  // ),
                ],
              ),
            ),
          ),
          const SizedBox(height: UIConstants.lg),
          _contentFor(selected.value),
        ],
      ),
    );
  }

  Widget _buildWideLayout(
    BuildContext context,
    Insets insets,
    ValueNotifier<SettingsSectionType> selected,
  ) {
    return Row(
      children: [
        _SettingsRail(
          selected: selected.value,
          onSelect: (type) => selected.value = type,
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              insets.section * 1.5,
              insets.section * 1.5,
              insets.section * 1.5,
              insets.section + MediaQuery.paddingOf(context).bottom,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 768),
                child: _contentFor(selected.value),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CompactTabItem extends StatelessWidget {
  const _CompactTabItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(UIConstants.sm - 2),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? colors.background : Colors.transparent,
            borderRadius: BorderRadius.circular(UIConstants.sm - 2),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: selected ? colors.foreground : colors.mutedForeground,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsRail extends ConsumerWidget {
  const _SettingsRail({required this.selected, required this.onSelect});

  final SettingsSectionType selected;
  final ValueChanged<SettingsSectionType> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = ShadTheme.of(context).colorScheme;
    final profile = ref.watch(profileProvider).value;
    final name = profile != null ? displayNameOf(profile) : '';
    final email = profile?.email ?? '';

    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: colors.muted.withValues(alpha: 0.15),
        border: Border(right: BorderSide(color: colors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              UIConstants.md,
              UIConstants.lg,
              UIConstants.md,
              UIConstants.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'User settings',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: colors.foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (name.isNotEmpty || email.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    name.isNotEmpty ? name : email,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.mutedForeground,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          _RailItem(
            icon: LucideIcons.slidersHorizontal,
            label: 'General',
            selected: selected == SettingsSectionType.general,
            onTap: () => onSelect(SettingsSectionType.general),
          ),
          // Future sections (uncomment when backend features exist):
          // _RailItem(
          //   icon: LucideIcons.bell,
          //   label: 'Notifications',
          //   selected: selected == SettingsSectionType.notifications,
          //   onTap: () => onSelect(SettingsSectionType.notifications),
          // ),
          // _RailItem(
          //   icon: LucideIcons.shieldCheck,
          //   label: 'Authentication',
          //   selected: selected == SettingsSectionType.authentication,
          //   onTap: () => onSelect(SettingsSectionType.authentication),
          // ),
          // _RailItem(
          //   icon: LucideIcons.laptop,
          //   label: 'Active sessions',
          //   selected: selected == SettingsSectionType.activeSessions,
          //   onTap: () => onSelect(SettingsSectionType.activeSessions),
          // ),
        ],
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: UIConstants.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: selected ? colors.brandSurface : Colors.transparent,
        borderRadius: BorderRadius.circular(UIConstants.sm),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(UIConstants.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: UIConstants.sm + 2,
            vertical: UIConstants.sm + 2,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? colors.primary : colors.mutedForeground,
              ),
              const SizedBox(width: UIConstants.sm + 2),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: selected ? colors.primary : colors.foreground,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
