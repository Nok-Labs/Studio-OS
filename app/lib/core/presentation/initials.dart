import 'package:studio_os/features/auth/data/models/profile.dart';

String initialsOf(ProfileData data) {
  final first = data.firstName?.trim() ?? '';
  final last = data.lastName?.trim() ?? '';

  // Both exist -> First letter of each
  if (first.isNotEmpty && last.isNotEmpty) {
    return '${first[0]}${last[0]}'.toUpperCase();
  }

  // Only firstName exists -> up to first 2 letters
  if (first.isNotEmpty) {
    return first.substring(0, first.length >= 2 ? 2 : 1).toUpperCase();
  }

  // Only lastName exists -> up to first 2 letters
  if (last.isNotEmpty) {
    return last.substring(0, last.length >= 2 ? 2 : 1).toUpperCase();
  }

  // Neither exists
  return '';
}
