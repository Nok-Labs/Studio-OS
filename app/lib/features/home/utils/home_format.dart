import 'package:intl/intl.dart';
import 'package:studio_os/core/utils/initials.dart';
import 'package:studio_os/features/auth/data/models/profile.dart';

/// Time-of-day greeting, without the name.
String greetingFor(DateTime now) {
  if (now.hour < 12) return 'Good morning';
  if (now.hour < 17) return 'Good afternoon';
  return 'Good evening';
}

/// The first name to greet: display name, else legal name, else the email
/// local part — the same precedence chrome uses everywhere else.
String firstNameOf(ProfileData profile) {
  final name = displayNameOf(profile).trim();
  if (name.isEmpty) return 'there';
  return name.split(RegExp(r'\s+')).first;
}

/// "Wednesday, 9 December" — the date under the greeting.
String fullDate(DateTime now) => DateFormat('EEEE, d MMMM').format(now);

/// A compact due-date label for a task row.
String dueLabel(DateTime due, DateTime now) {
  final local = due.toLocal();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(local.year, local.month, local.day);
  final delta = day.difference(today).inDays;

  if (delta < 0) return 'Overdue';
  if (delta == 0) return 'Due today';
  if (delta == 1) return 'Tomorrow';
  if (delta < 7) return DateFormat('EEEE').format(local);
  return DateFormat('d MMM').format(local);
}

/// "Updated just now" / "Updated 2h ago" / "Updated 3d ago".
String updatedLabel(DateTime at, DateTime now) {
  final delta = now.difference(at.toLocal());
  if (delta.inMinutes < 1) return 'Updated just now';
  if (delta.inHours < 1) return 'Updated ${delta.inMinutes}m ago';
  if (delta.inDays < 1) return 'Updated ${delta.inHours}h ago';
  if (delta.inDays < 7) return 'Updated ${delta.inDays}d ago';
  return 'Updated ${DateFormat('d MMM').format(at.toLocal())}';
}
