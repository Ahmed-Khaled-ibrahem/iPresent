import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ipresent/models/course_model.dart';
import '../models/university_model.dart';

// ─── Database ref ─────────────────────────────────────────────────────────────
final rtdbProvider = Provider<FirebaseDatabase>((_) {
  return FirebaseDatabase.instance;
});

// ─── Courses stream ───────────────────────────────────────────────────────────
final coursesStreamProvider = StreamProvider<List<Course>>((ref) {
  final db = ref.watch(rtdbProvider);
  return db.ref('courses').onValue.map((event) {
    final data = event.snapshot.value as Map<dynamic, dynamic>?;
    if (data == null) return [];
    return data.entries
        .map((e) => Course.fromSnapshot(e.key.toString(), e.value))
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));
  });
});

final coursesByDayProvider = Provider.family<List<Course>, DateTime>((
  ref,
  date,
) {
  final coursesAsync = ref.watch(coursesStreamProvider);

  return coursesAsync.when(
    data: (courses) {
      return courses.where((course) {
        return course.classes.any((c) => _sameDay(c.dateTime, date));
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

final allCoursesProvider = Provider<List<Course>>((ref) {
  final coursesAsync = ref.watch(coursesStreamProvider);

  return coursesAsync.when(
    data: (courses) {
      return courses.toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

bool _sameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

// ─── Universities stream ──────────────────────────────────────────────────────
final universitiesStreamProvider = StreamProvider<List<University>>((ref) {
  final db = ref.watch(rtdbProvider);
  return db.ref('universities').onValue.map((event) {
    final data = event.snapshot.value as Map<dynamic, dynamic>?;
    if (data == null) return [];
    return data.entries
        .map((e) => University.fromSnapshot(e.key.toString(), e.value))
        .toList()
      ..sort((a, b) => a.code.compareTo(b.code));
  });
});

// ─── Level Codes (helper for registration) ───────────────────────────────────
final allLevelCodesProvider = FutureProvider<List<String>>((ref) async {
  final unis = await ref.watch(universitiesStreamProvider.future);
  final Set<String> codes = {};
  for (var u in unis) {
    for (var p in u.programmes) {
      for (var l in p.levels) {
        codes.add(l.code);
      }
    }
  }
  return codes.toList()..sort();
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
  Future<void> saveCourse(Course course) async {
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
