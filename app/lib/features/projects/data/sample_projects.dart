import 'package:studio_os/features/projects/data/models/project.dart';

/// Flip to `false` to go back to reading the real list from the server.
///
/// Only consulted in debug builds — the controller checks `kDebugMode` before
/// using the fixtures, so they cannot reach a release build.
const bool previewProjects = true;

/// Fixture projects for designing the card and the grid.
///
/// Deliberately varied: short and long names, a missing summary, a one-word
/// summary, and dates spread over weeks — the states a real list mixes.
List<ProjectData> sampleProjects() {
  final now = DateTime.now();

  ProjectData project({
    required String id,
    required String name,
    String? summary,
    required Duration updatedAgo,
    String status = 'active',
  }) {
    return ProjectData(
      id: id,
      ownerId: 'sample-user',
      name: name,
      summary: summary,
      status: status,
      createdAt: now.subtract(updatedAgo + const Duration(days: 30)),
      updatedAt: now.subtract(updatedAgo),
    );
  }

  return [
    project(
      id: 'p1',
      name: 'Riverside Pavilion',
      summary:
          'Timber-and-glass pavilion for the riverside park. Structural '
          'drawings at 60%, waiting on the council’s flood response.',
      updatedAgo: const Duration(hours: 3),
    ),
    project(
      id: 'p2',
      name: 'Northgate Retail Fit-out',
      updatedAgo: const Duration(days: 2),
    ),
    project(
      id: 'p3',
      name: 'Adeyemi Residence',
      summary: 'Two-storey rear extension. Client wants a sheltered courtyard.',
      updatedAgo: const Duration(days: 6),
    ),
    project(
      id: 'p4',
      name: 'Halcyon Studio Brand Refresh',
      summary:
          'Identity, signage and the new type system. Phase one shipped; the '
          'wayfinding pack is still out for review and the client asked for a '
          'second pass on the monogram.',
      updatedAgo: const Duration(days: 11),
    ),
    project(
      id: 'p5',
      name: 'Meridian Offices',
      summary: 'Phase 2 interior works.',
      updatedAgo: const Duration(days: 24),
    ),
    project(
      id: 'p6',
      name: 'Ogun State Library',
      summary: 'Competition entry due 14 March. Three schemes on the table.',
      updatedAgo: const Duration(days: 41),
      status: 'archived',
    ),
    project(
      id: 'p7',
      name: 'Tidewater Boathouse',
      summary: '',
      updatedAgo: const Duration(days: 68),
    ),
  ];
}
