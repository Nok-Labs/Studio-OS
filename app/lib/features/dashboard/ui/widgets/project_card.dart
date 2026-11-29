import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/constants/constants.dart';
import 'package:studio_os/features/dashboard/ui/widgets/project_status_badge.dart';
import 'package:studio_os/features/projects/data/models/project.dart';
import 'package:timeago/timeago.dart' as timeago;

/// One project in the overview grid.
class ProjectCard extends StatelessWidget {
  const ProjectCard({super.key, required this.project, this.onTap});

  final ProjectData project;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;
    final summary = project.summary?.trim() ?? '';
    final radius = ShadTheme.of(context).radius;

    return Material(
      color: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        hoverColor: colors.muted,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ProjectBanner(seed: project.id),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(UIConstants.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.name,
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
                        ProjectStatusBadge(status: project.status),
                        const Spacer(),
                        Flexible(
                          child: Text(
                            'Updated ${timeago.format(project.updatedAt)}',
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
