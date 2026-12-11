import 'package:flutter/widgets.dart';

/// A flat group of navigation entries.
class NavSection {
  const NavSection({this.label, required this.entries});

  final String? label;
  final List<NavLink> entries;
}

/// A single destination in the rail.
final class NavLink {
  const NavLink({
    required this.label,
    required this.routeName,
    required this.icon,
    this.pathParameters = const <String, String>{},
  });

  final String label;
  final String routeName;
  final IconData icon;
  final Map<String, String> pathParameters;
}

/// Returns the link whose route name matches [currentName].
///
/// Route names come from GoRouter, so query strings do not affect the match.
/// Returns null when the current page has no name or no link matches.
NavLink? matchNavLink(Iterable<NavLink> links, String? currentName) {
  if (currentName == null) return null;

  for (final link in links) {
    if (link.routeName == currentName) return link;
  }

  return null;
}
