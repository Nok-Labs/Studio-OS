import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/theme/color_scheme.dart';
import 'package:studio_os/features/projects/data/models/project.dart';
import 'package:timeago/timeago.dart' as timeago;

/// One project in the overview grid.
///
/// The banner is decorative identity, not content: seeded by project id so it
/// stays stable across renames, and cheap to render when the list grows.
class ProjectCard extends StatelessWidget {
  const ProjectCard({super.key, required this.project});

  final ProjectData project;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = ShadTheme.of(context).colorScheme;
    final summary = project.summary?.trim() ?? '';

    final radius = ShadTheme.of(context).radius;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.card,
        border: Border.all(color: colors.border),
        borderRadius: radius,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ProjectBanner(seed: project.id),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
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
                    const SizedBox(height: 6),
                    Expanded(
                      child: summary.isEmpty
                          ? const SizedBox.shrink()
                          : Text(
                              summary,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.mutedForeground,
                                height: 1.4,
                              ),
                            ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (project.status.toLowerCase() != 'active')
                          _StatusPill(status: project.status)
                        else
                          const SizedBox.shrink(),
                        const Spacer(),
                        Text(
                          'Updated ${timeago.format(project.updatedAt)}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.mutedForeground,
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

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    final label = status.isEmpty ? 'active' : status;
    final archived = label.toLowerCase() == 'archived';

    final fg = archived ? colors.mutedForeground : colors.primary;
    final bg = archived ? colors.muted : colors.brandSurface;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label[0].toUpperCase() + label.substring(1),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: fg,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
