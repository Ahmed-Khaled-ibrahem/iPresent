import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/course_model.dart';

final coursesStreamProvider = StreamProvider<List<Course>>((ref) {
  final firestore = FirebaseFirestore.instance;

  return firestore
      .collection('courses')
      .snapshots()
      .map(
        (snap) => snap.docs
            .map((d) => Course.fromFirebase(d))
            .toList(),
      );
});

final coursesRepositoryProvider = Provider<CoursesRepository>((ref) {
  return CoursesRepository(FirebaseFirestore.instance);
});

class CoursesRepository {
  final FirebaseFirestore _firestore;

  CoursesRepository(this._firestore);

  CollectionReference<Map<String, dynamic>> get _coursesRef =>
      _firestore.collection('courses');

  Future<String> createCourse({
    required String name,
    required String levelCode,
    String? instructorId,
  }) async {
    final docRef = _coursesRef.doc();
    final course = Course(
      id: docRef.id,
      name: name,
      levelCode: levelCode,
      instructorId: instructorId,
      sessions: [],
    );

    await docRef.set(course.toFirebase());
    return docRef.id;
  }

  Future<void> updateCourse({
    required Course course,
  }) async {
    await _coursesRef
        .doc(course.id)
        .set(course.toFirebase(), SetOptions(merge: true));
  }

  Future<void> deleteCourse(String courseId) async {
    await _coursesRef.doc(courseId).delete();
  }
}
