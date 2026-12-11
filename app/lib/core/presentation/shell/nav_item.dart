import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/core/presentation/shell/nav_model.dart';

/// One destination row in the rail.
class NavItem extends StatelessWidget {
  const NavItem({
    super.key,
    required this.link,
    required this.selected,
    required this.collapsed,
    this.onNavigate,
  });

  final NavLink link;
  final bool selected;
  final bool collapsed;
  final VoidCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final shad = ShadTheme.of(context);
    final foreground = selected
        ? shad.colorScheme.primary
        : shad.colorScheme.mutedForeground;

    return Semantics(
      button: true,
      selected: selected,
      label: link.label,
      child: InkWell(
        onTap: () {
          onNavigate?.call();
          context.goNamed(link.routeName, pathParameters: link.pathParameters);
        },
        borderRadius: BorderRadius.circular(6),
        hoverColor: shad.colorScheme.accent.withValues(alpha: 0.45),

        child: Container(
          height: UIConstants.railControlHeight,
          margin: const EdgeInsets.only(bottom: 2),

          padding: EdgeInsets.symmetric(
            horizontal: collapsed ? 0 : UIConstants.sm,
          ),

          decoration: BoxDecoration(
            color: selected ? shad.colorScheme.accent : null,
            borderRadius: BorderRadius.circular(6),
          ),

          child: Row(
            mainAxisAlignment: collapsed
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,

            children: [
              Icon(link.icon, size: UIConstants.iconMd, color: foreground),
              if (!collapsed) ...[
                const SizedBox(width: UIConstants.sm),

                Expanded(
                  child: Text(
                    link.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: shad.textTheme.small.copyWith(
                      fontSize: 14,
                      color: foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
