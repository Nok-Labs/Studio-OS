import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/shell/nav_item.dart';
import 'package:studio_os/core/presentation/shell/nav_model.dart';
import 'package:studio_os/core/presentation/shell/nav_rail_footer.dart';

/// Rail width: a 232px control column plus 12px breathing room on each side.
const double kRailExpandedWidth = 260;
const double _collapsedWidth = 64;
const double _railPadding = 12;

/// The persistent navigation rail. It paints the header, sections, and footer;
/// it owns only the collapsed state.
class NavRail extends HookWidget {
  const NavRail({
    super.key,
    required this.sections,
    required this.header,
    required this.activeName,
    this.onNavigate,
  });

  final List<NavSection> sections;
  final Widget header;
  final String? activeName;
  final VoidCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final shad = ShadTheme.of(context);
    final compact =
        MediaQuery.sizeOf(context).width < UIConstants.shellBreakpoint;
    final isCollapsed = useState(false);
    final collapsed = isCollapsed.value && !compact;
    final links = _allLinks(sections).toList();
    assert(
      links.map((link) => link.routeName).toSet().length == links.length,
      'Rail links must have unique route names.',
    );
    final active = matchNavLink(links, activeName);

    // The rail is a fixed header, a scrolling middle, and a fixed footer.
    // Only the middle scrolls; the header and account controls stay put.
    return Material(
      color: shad.colorScheme.background,
      child: Container(
        width: collapsed ? _collapsedWidth : kRailExpandedWidth,
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: shad.colorScheme.border)),
        ),
        child: Column(
          children: [
            // Header: the caller's card and the collapse control.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: _railPadding),
              child: SizedBox(
                height: 58,
                child: _RailHeader(
                  header: header,
                  collapsed: collapsed,
                  compact: compact,
                  onToggle: () => isCollapsed.value = !isCollapsed.value,
                ),
              ),
            ),
            const ShadSeparator.horizontal(margin: EdgeInsets.zero),

            // Middle: the navigation sections.
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: UIConstants.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, section) in sections.indexed) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: _railPadding,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (!collapsed && section.label != null)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  UIConstants.sm,
                                  UIConstants.md,
                                  UIConstants.sm,
                                  UIConstants.xs,
                                ),
                                child: Text(
                                  section.label!,
                                  style: shad.textTheme.small.copyWith(
                                    fontSize: 13,
                                    color: shad.colorScheme.mutedForeground,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            for (final link in section.entries)
                              NavItem(
                                link: link,
                                selected: link == active,
                                collapsed: collapsed,
                                onNavigate: onNavigate,
                              ),
                            const SizedBox(height: UIConstants.sm),
                          ],
                        ),
                      ),
                      if (i < sections.length - 1)
                        const ShadSeparator.horizontal(margin: EdgeInsets.zero),
                    ],
                    const SizedBox(height: UIConstants.sm),
                  ],
                ),
              ),
            ),

            // Footer: settings, help, and the current account.
            NavRailFooter(collapsed: collapsed),
          ],
        ),
      ),
    );
  }
}

class _RailHeader extends StatelessWidget {
  const _RailHeader({
    required this.header,
    required this.collapsed,
    required this.compact,
    required this.onToggle,
  });

  final Widget header;
  final bool collapsed;
  final bool compact;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final shad = ShadTheme.of(context);

    // A drawer has no collapse affordance; the close gesture handles it.
    if (compact) return Center(child: header);

    // Collapsed: the header is the expand control. Dropping the separate
    // toggle keeps the header to one comfortable row.
    if (collapsed) {
      return Center(
        child: Semantics(
          button: true,
          label: 'Expand rail',
          child: ShadTooltip(
            builder: (context) => const Text('Expand rail'),
            child: InkWell(
              onTap: onToggle,
              borderRadius: BorderRadius.circular(8),
              hoverColor: shad.colorScheme.accent.withValues(alpha: 0.45),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Center(child: header),
              ),
            ),
          ),
        ),
      );
    }

    // Expanded: the header takes the column; the toggle sits beside it.
    final toggle = Semantics(
      button: true,
      label: 'Collapse rail',
      child: ShadIconButton.ghost(
        onPressed: onToggle,
        width: 24,
        height: 24,
        foregroundColor: shad.colorScheme.mutedForeground,
        icon: const Icon(LucideIcons.panelLeftClose, size: UIConstants.iconSm),
      ),
    );

    return Row(
      children: [
        Expanded(child: header),
        const SizedBox(width: UIConstants.xs),
        toggle,
      ],
    );
  }
}

/// The Studio OS mark. It shows the full logo when given room and the square
/// mark when squeezed into the collapsed rail.
class RailBrand extends StatelessWidget {
  const RailBrand({super.key});

  @override
  Widget build(BuildContext context) {
    final shad = ShadTheme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final tight = constraints.maxWidth < 160;

        return Align(
          alignment: tight ? Alignment.center : Alignment.centerLeft,
          child: SvgPicture.asset(
            tight
                ? 'assets/svgs/logo/black.svg'
                : 'assets/svgs/logo/black_full.svg',
            height: 22,
            colorFilter: ColorFilter.mode(
              shad.colorScheme.foreground,
              BlendMode.srcIn,
            ),
          ),
        );
      },
    );
  }
}

Iterable<NavLink> _allLinks(List<NavSection> sections) =>
    sections.expand((section) => section.entries);
