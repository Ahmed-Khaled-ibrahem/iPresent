import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/profile.dart';

class ProfileNotifier extends Notifier<Profile?> {
  @override
  Profile? build() => null;

  void setProfile(Profile profile) {
    state = profile;
  }

  void update({
    String? firstName,
    String? lastName,
    String? profilePictureUrl,
    String? universityId,
    String? phoneId,
    String? phoneModel,
    DateTime? lastTimeReLinked,
    UserRole? role,
    String? email,
  }) {
    final current = state;
    if (current == null) return;

    state = Profile(
      id: current.id,
      role: role ?? current.role,
      email: email ?? current.email,
      firstName: firstName ?? current.firstName,
      lastName: lastName ?? current.lastName,
      profilePictureUrl: profilePictureUrl ?? current.profilePictureUrl,
      universityId: universityId ?? current.universityId,
      createdAt: current.createdAt,
      updatedAt: DateTime.now(),
      phoneId: phoneId ?? current.phoneId,
      phoneModel: phoneModel ?? current.phoneModel,
      lastTimeReLinked: lastTimeReLinked ?? current.lastTimeReLinked,
    );
  }

  void clear() => state = null;
}

// ─── Provider ─────────────────────────────────────────────────────────────────

final profileProvider = NotifierProvider<ProfileNotifier, Profile?>(
  ProfileNotifier.new,
);

// ─── Convenience Selectors (read specific fields without watching full profile)

final profileRoleProvider = Provider<UserRole?>(
  (ref) => ref.watch(profileProvider)?.role,
);

final profileFullNameProvider = Provider<String>((ref) {
  final profile = ref.watch(profileProvider);
  if (profile == null) return '';
  final first = profile.firstName ?? '';
  final last = profile.lastName ?? '';
  return '$first $last'.trim();
});

final isLoggedInProvider = Provider<bool>(
  (ref) => ref.watch(profileProvider) != null,
);
