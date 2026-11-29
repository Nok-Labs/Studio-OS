import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/features/dashboard/ui/widgets/project_status_badge.dart';
import 'package:studio_os/features/projects/data/models/project.dart';
import 'package:timeago/timeago.dart' as timeago;

/// One project in the overview grid.
///
/// Hover/click styling is active now; tap is a no-op until the project detail
/// screen exists.
class ProjectCard extends StatefulWidget {
  const ProjectCard({super.key, required this.project, this.onTap});

  final ProjectData project;
  final VoidCallback? onTap;

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;
    final summary = widget.project.summary?.trim() ?? '';
    final radius = ShadTheme.of(context).radius;
    final background = _hovered ? colors.muted : colors.card;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          decoration: BoxDecoration(
            color: background,
            border: Border.all(color: colors.border),
            borderRadius: radius,
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ProjectBanner(seed: widget.project.id),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(UIConstants.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.project.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.cardForeground,
                          ),
                        ),
                        const SizedBox(height: UIConstants.xs),
                        Expanded(
                          child: Text(
                            summary.isEmpty ? 'No summary yet' : summary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.mutedForeground,
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: UIConstants.sm),
                        Row(
                          children: [
                            ProjectStatusBadge(status: widget.project.status),
                            const Spacer(),
                            Flexible(
                              child: Text(
                                'Updated ${timeago.format(widget.project.updatedAt)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.mutedForeground,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// DiceBear waves strip. Seeded by id, not name — renaming shouldn't give the
/// project a new face.
class _ProjectBanner extends StatelessWidget {
  const _ProjectBanner({required this.seed});

  final String seed;

  String get _url =>
      'https://api.dicebear.com/11.x/waves/svg?seed=${Uri.encodeComponent(seed)}';

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 12,
      width: double.infinity,
      child: SvgPicture.network(
        _url,
        fit: BoxFit.cover,
        placeholderBuilder: (_) => _BannerFallback(seed: seed),
        errorBuilder: (_, _, _) => _BannerFallback(seed: seed),
      ),
    );
  }
}

/// Deterministic colour so the banner slot never flashes empty.
class _BannerFallback extends StatelessWidget {
  const _BannerFallback({required this.seed});

  final String seed;

  @override
  Widget build(BuildContext context) {
    final hue = (seed.hashCode % 360).abs().toDouble();
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            HSLColor.fromAHSL(1, hue, 0.35, 0.85).toColor(),
            HSLColor.fromAHSL(1, (hue + 28) % 360, 0.40, 0.78).toColor(),
          ],
        ),
      ),
    );
  }
}
