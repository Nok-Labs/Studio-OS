import 'package:studio_os/features/auth/data/models/profile.dart';

/// Whether the account has both names the app asks for during onboarding.
bool hasCompleteName(ProfileData data) {
  return (data.firstName?.trim().isNotEmpty ?? false) &&
      (data.lastName?.trim().isNotEmpty ?? false);
}

/// Human-readable name for chrome (account menu, account screen): the display
/// name when set, otherwise first + last, otherwise the email's local part.
String displayNameOf(ProfileData data) {
  final display = data.displayName?.trim() ?? '';
  if (display.isNotEmpty) return display;

  final full = [data.firstName, data.lastName]
      .map((part) => part?.trim() ?? '')
      .where((part) => part.isNotEmpty)
      .join(' ');
  if (full.isNotEmpty) return full;

  final email = data.email.trim();
  final at = email.indexOf('@');
  return at > 0 ? email.substring(0, at) : email;
}
