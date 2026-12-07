import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/errors/api_failure.dart';
import '../data/profile_api.dart';

/// The signed-in Trader's avatar address (`GET /me/profile`, D-99), read
/// once per session and again after the Profile tab changes it; null for a
/// guest, an administrator (no profile), without an avatar or when the read
/// fails (the top bar then shows the account icon).
final ownAvatarProvider = FutureProvider<String?>((ref) async {
  final session = ref.watch(sessionControllerProvider);
  if (session is! SignedIn || session.role != UserRole.trader) return null;
  try {
    return (await ref.watch(profileApiProvider).profile()).avatarUrl;
  } on ApiFailure {
    return null;
  }
});
