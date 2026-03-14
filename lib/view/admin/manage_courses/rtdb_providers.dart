import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ipresent/view/admin/manage_courses/rtdb_models.dart';

// ─── Database ref ─────────────────────────────────────────────────────────────
final rtdbProvider = Provider<FirebaseDatabase>((_) {
  return FirebaseDatabase.instanceFor(
    app: FirebaseDatabase.instance.app,
    databaseURL: 'https://ipresent-fb-default-rtdb.firebaseio.com/',
  );
});

// ─── Courses stream ───────────────────────────────────────────────────────────
final coursesStreamProvider = StreamProvider<List<RtdbCourse>>((ref) {
  final db = ref.watch(rtdbProvider);
  return db.ref('courses').onValue.map((event) {
    final data = event.snapshot.value as Map<dynamic, dynamic>?;
    if (data == null) return [];
    return data.entries
        .map((e) => RtdbCourse.fromSnapshot(e.key.toString(), e.value))
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));
  });
});

// ─── Universities stream ──────────────────────────────────────────────────────
final universitiesStreamProvider = StreamProvider<List<RtdbUniversity>>((ref) {
  final db = ref.watch(rtdbProvider);
  return db.ref('universities').onValue.map((event) {
    final data = event.snapshot.value as Map<dynamic, dynamic>?;
    if (data == null) return [];
    return data.entries
        .map((e) => RtdbUniversity.fromSnapshot(e.key.toString(), e.value))
        .toList()
      ..sort((a, b) => a.code.compareTo(b.code));
  });
});

// ─── RTDB Repository ──────────────────────────────────────────────────────────
final rtdbRepositoryProvider = Provider<RtdbRepository>((ref) {
  return RtdbRepository(ref.watch(rtdbProvider));
});

class RtdbRepository {
  final FirebaseDatabase _db;

  RtdbRepository(this._db);

  DatabaseReference get _courses => _db.ref('courses');

  DatabaseReference get _unis => _db.ref('universities');

  // ── Courses ──────────────────────────────────────────────────────────────────
  Future<void> saveCourse(RtdbCourse course) async {
    await _courses.child(course.id).set(course.toMap());
  }

  Future<void> deleteCourse(String courseId) async {
    await _courses.child(courseId).remove();
  }

  Future<void> addClassToCourse(String courseId, String isoDate) async {
    final snap = await _courses.child(courseId).child('classes').get();

    int nextIndex = 0;

    if (snap.exists) {
      final value = snap.value;

      if (value is List) {
        nextIndex = value.length;
      } else if (value is Map) {
        final keys = value.keys
            .map((k) => int.tryParse(k.toString()) ?? -1)
            .where((k) => k >= 0)
            .toList();

        if (keys.isNotEmpty) {
          nextIndex = keys.reduce((a, b) => a > b ? a : b) + 1;
        }
      }
    }

    await _courses
        .child(courseId)
        .child('classes')
        .child(nextIndex.toString())
        .set(isoDate);
  }

  Future<void> removeClassFromCourse(String courseId, int index) async {
    await _courses
        .child(courseId)
        .child('classes')
        .child(index.toString())
        .remove();
  }

  // ── Universities ─────────────────────────────────────────────────────────────
  Future<void> setUniversityName(String code, String name) async {
    await _unis.child(code).child('name').set(name);
  }

  Future<void> deleteUniversity(String code) async {
    await _unis.child(code).remove();
  }

  Future<void> setProgrammeName(
    String uniCode,
    String progCode,
    String name,
  ) async {
    await _unis
        .child(uniCode)
        .child('programmes')
        .child(progCode)
        .child('name')
        .set(name);
  }

  Future<void> deleteProgramme(String uniCode, String progCode) async {
    await _unis.child(uniCode).child('programmes').child(progCode).remove();
  }

  Future<void> setLevelName(
    String uniCode,
    String progCode,
    String levelCode,
    String name,
  ) async {
    await _unis
        .child(uniCode)
        .child('programmes')
        .child(progCode)
        .child('levels')
        .child(levelCode)
        .child('name')
        .set(name);
  }

  Future<void> deleteLevel(
    String uniCode,
    String progCode,
    String levelCode,
  ) async {
    await _unis
        .child(uniCode)
        .child('programmes')
        .child(progCode)
        .child('levels')
        .child(levelCode)
        .remove();
  }

  Future<void> setLevelCourses(
    String uniCode,
    String progCode,
    String levelCode,
    List<String> courseIds,
  ) async {
    final map = <String, dynamic>{};
    for (int i = 0; i < courseIds.length; i++) {
      map[i.toString()] = courseIds[i];
    }
    await _unis
        .child(uniCode)
        .child('programmes')
        .child(progCode)
        .child('levels')
        .child(levelCode)
        .child('courses')
        .set(map.isEmpty ? null : map);
  }
}
