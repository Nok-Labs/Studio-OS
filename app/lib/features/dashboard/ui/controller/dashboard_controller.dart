import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:studio_os/features/projects/data/models/project.dart';
import 'package:studio_os/features/projects/ui/controller/projects_controller.dart';

part 'dashboard_controller.g.dart';

enum ProjectFilter { all, draft, active, completed }

typedef DashboardProjectsView = ({
  List<ProjectData> recents,
  List<ProjectData> older,
  bool hasAny,
});

@riverpod
class DashboardFilter extends _$DashboardFilter {
  @override
  ProjectFilter build() => ProjectFilter.all;

  void setFilter(ProjectFilter filter) => state = filter;
}

@riverpod
class DashboardSearchQuery extends _$DashboardSearchQuery {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
}

/// Filters [projectsProvider] by status and search query, drops archived
/// projects, then splits into Recents (activity within 7 days, capped at 3,
/// falling back to the 3 most recent) and Older.
@riverpod
AsyncValue<DashboardProjectsView> filteredProjects(Ref ref) {
  final projectsAsync = ref.watch(projectsProvider);
  final filter = ref.watch(dashboardFilterProvider);
  final query = ref.watch(dashboardSearchQueryProvider).trim().toLowerCase();

  return projectsAsync.whenData((projects) {
    if (projects.isEmpty) {
      return (recents: const [], older: const [], hasAny: false);
    }

    final byStatus = switch (filter) {
      ProjectFilter.all => projects,
      ProjectFilter.draft => projects.where(
        (p) => p.status.toLowerCase() == 'draft',
      ),
      ProjectFilter.active => projects.where(
        (p) => p.status.toLowerCase() == 'active',
      ),
      ProjectFilter.completed => projects.where(
        (p) => p.status.toLowerCase() == 'completed',
      ),
    };

    final filtered = query.isEmpty
        ? byStatus.toList()
        : byStatus
              .where(
                (p) =>
                    p.name.toLowerCase().contains(query) ||
                    (p.summary ?? '').toLowerCase().contains(query),
              )
              .toList();

    final live = filtered.where((p) => p.archivedAt == null).toList();
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    var recents = live
        .where((p) => (p.lastActivityAt ?? p.updatedAt).isAfter(cutoff))
        .toList();
    if (recents.isEmpty) {
      recents = live.take(3).toList();
    } else if (recents.length > 3) {
      recents = recents.take(3).toList();
    }

    final recentIds = recents.map((p) => p.id).toSet();
    final older = live.where((p) => !recentIds.contains(p.id)).toList();

    return (recents: recents, older: older, hasAny: live.isNotEmpty);
  });
}
