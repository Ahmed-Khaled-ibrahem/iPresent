import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/profile.dart';

// ─── Firestore instance ───────────────────────────────────────────────────────
final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

// ─── All users stream (realtime) ─────────────────────────────────────────────
final allUsersStreamProvider = StreamProvider<List<Profile>>((ref) {
  return ref
      .watch(firestoreProvider)
      .collection('profiles')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((d) => Profile.fromFirebase(d)).toList());
});

// ─── Instructors stream ──────────────────────────────────────────────────────
final instructorsStreamProvider = StreamProvider<List<Profile>>((ref) {
  return ref
      .watch(firestoreProvider)
      .collection('profiles')
      .where('role', isEqualTo: UserRole.instructor.name)
      .snapshots()
      .map((snap) => snap.docs.map((d) => Profile.fromFirebase(d)).toList());
});

final studentsByLevelProvider = StreamProvider.family<List<Profile>, String>((
  ref,
  levelCode,
) {
  return ref
      .watch(firestoreProvider)
      .collection('profiles')
      .where('role', isEqualTo: UserRole.student.name)
      .where('levelCode', isEqualTo: levelCode)
      .snapshots()
      .map((snap) => snap.docs.map((d) => Profile.fromFirebase(d)).toList());
});

// ─── Users count by role ──────────────────────────────────────────────────────
final userCountsProvider = Provider<AsyncValue<Map<String, int>>>((ref) {
  final usersAsync = ref.watch(allUsersStreamProvider);

  return usersAsync.whenData((users) {
    int students = 0, instructors = 0, admins = 0;

    for (final u in users) {
      switch (u.role) {
        case UserRole.student:
          students++;
          break;
        case UserRole.instructor:
          instructors++;
          break;
        case UserRole.admin:
          admins++;
          break;
      }
    }

    return {
      'total': users.length,
      'student': students,
      'instructor': instructors,
      'admin': admins,
    };
  });
});

// ─── Single user stream ───────────────────────────────────────────────────────
final userStreamProvider = StreamProvider.family<Profile?, String>((
  ref,
  userId,
) {
  return ref
      .watch(firestoreProvider)
      .collection('profiles')
      .doc(userId)
      .snapshots()
      .map((doc) => doc.exists ? Profile.fromFirebase(doc) : null);
});

// ─── Search state ─────────────────────────────────────────────────────────────
enum SearchType { name, email, id }

class SearchState {
  final String query;
  final SearchType type;

  const SearchState({this.query = '', this.type = SearchType.name});

  SearchState copyWith({String? query, SearchType? type}) {
    return SearchState(query: query ?? this.query, type: type ?? this.type);
  }
}

// ─── Search Notifier (Riverpod 2) ─────────────────────────────────────────────
class SearchNotifier extends Notifier<SearchState> {
  @override
  SearchState build() {
    return const SearchState();
  }

  void updateQuery(String q) {
    state = state.copyWith(query: q);
  }

  void updateType(SearchType t) {
    state = state.copyWith(type: t);
  }
}

final searchProvider = NotifierProvider<SearchNotifier, SearchState>(
  SearchNotifier.new,
);

// ─── Search results ───────────────────────────────────────────────────────────
final searchResultsProvider = Provider<AsyncValue<List<Profile>>>((ref) {
  final allUsers = ref.watch(allUsersStreamProvider);
  final search = ref.watch(searchProvider);

  return allUsers.when(
    data: (users) {
      final q = search.query.trim().toLowerCase();

      if (q.isEmpty) {
        return const AsyncValue.data([]);
      }

      final results = users.where((u) {
        switch (search.type) {
          case SearchType.name:
            final full = '${u.firstName ?? ''} ${u.lastName ?? ''}'
                .toLowerCase();
            return full.contains(q);

          case SearchType.email:
            return u.email.toLowerCase().contains(q);

          case SearchType.id:
            return u.id.toLowerCase().contains(q) ||
                (u.universityId?.toLowerCase().contains(q) ?? false);
        }
      }).toList();

      return AsyncValue.data(results);
    },
    loading: () => const AsyncValue.loading(),
    error: (e, s) => AsyncValue.error(e, s),
  );
});

// ─── Users repository ─────────────────────────────────────────────────────────
final usersRepositoryProvider = Provider<UsersRepository>((ref) {
  return UsersRepository(
    ref.watch(firestoreProvider),
    ref.watch(firebaseAuthProvider),
  );
});

class UsersRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  UsersRepository(this._firestore, this._auth);

  Future<void> updateProfile(Profile profile) async {
    await _firestore.collection('profiles').doc(profile.id).update({
      ...profile.toFirebase(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteUser(String userId) async {
    await _firestore.collection('profiles').doc(userId).delete();
  }

  Future<String> createUser({
    required String email,
    required String password,
    required Profile profile,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = cred.user!.uid;
    final now = DateTime.now();

    final newProfile = Profile(
      id: uid,
      role: profile.role,
      email: email,
      firstName: profile.firstName,
      lastName: profile.lastName,
      universityId: profile.universityId,
      levelCode: profile.levelCode,
      phoneId: profile.phoneId,
      phoneModel: profile.phoneModel,
      createdAt: now,
      updatedAt: now,
    );

    await _firestore
        .collection('profiles')
        .doc(uid)
        .set(newProfile.toFirebase());

    return uid;
  }
}
