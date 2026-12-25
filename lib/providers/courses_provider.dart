import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/course_model.dart';
import '../models/session.dart';
import '../models/attendance_model.dart';
import '../models/profile.dart';
import '../view/admin/courses_management/mockup/course_timing.dart';
import '../models/notification_model.dart';
import 'notifications_provider.dart';
import 'profile.dart';
import 'package:intl/intl.dart';

final coursesStreamProvider = StreamProvider<List<Course>>((ref) {
  final firestore = FirebaseFirestore.instance;

  return firestore
      .collection('courses')
      .snapshots()
      .map((snap) => snap.docs.map((d) => Course.fromFirebase(d)).toList());
});

final instructorCoursesProvider = StreamProvider.family<List<Course>, String>((
  ref,
  instructorId,
) {
  return FirebaseFirestore.instance
      .collection('courses')
      .where('instructorId', isEqualTo: instructorId)
      .snapshots()
      .map((snap) => snap.docs.map((d) => Course.fromFirebase(d)).toList());
});

final coursesByLevelStreamProvider =
    StreamProvider.family<List<Course>, String>((ref, levelCode) {
      return FirebaseFirestore.instance
          .collection('courses')
          .where('levelCode', isEqualTo: levelCode)
          .snapshots()
          .map((snap) => snap.docs.map((d) => Course.fromFirebase(d)).toList());
    });

final courseStreamProvider = StreamProvider.family<Course?, String>((
  ref,
  courseId,
) {
  return FirebaseFirestore.instance
      .collection('courses')
      .doc(courseId)
      .snapshots()
      .map((doc) => doc.exists ? Course.fromFirebase(doc) : null);
});

final activeSessionsProvider = Provider<AsyncValue<List<(Course, Session)>>>((
  ref,
) {
  final profile = ref.watch(profileProvider);
  if (profile == null ||
      profile.role != UserRole.student ||
      profile.levelCode == null) {
    return const AsyncValue.data([]);
  }

  final coursesAsync = ref.watch(
    coursesByLevelStreamProvider(profile.levelCode!),
  );

  return coursesAsync.whenData((courses) {
    final now = DateTime.now();
    final List<(Course, Session)> active = [];

    for (final course in courses) {
      for (final session in course.sessions) {
        if (session.status == SessionStatus.offline &&
            session.recordMethod == RecordMethod.auto &&
            now.isAfter(session.startTime) &&
            now.isBefore(session.endTime)) {
          // Filter by section
          if (session.section.isEmpty ||
              profile.sectionNames.contains(session.section)) {
            active.add((course, session));
          }
        }
      }
    }
    return active;
  });
});

/// Sessions happening today (same day), regardless of time
final todaySessionsProvider = Provider<AsyncValue<List<(Course, Session)>>>(
  (ref) {
    final profile = ref.watch(profileProvider);
    if (profile == null ||
        profile.role != UserRole.student ||
        profile.levelCode == null) {
      return const AsyncValue.data([]);
    }

    final coursesAsync = ref.watch(
      coursesByLevelStreamProvider(profile.levelCode!),
    );

    return coursesAsync.whenData((courses) {
      final today = DateTime.now();
      final List<(Course, Session)> todaySessions = [];

      for (final course in courses) {
        for (final session in course.sessions) {
          if (DateUtils.isSameDay(session.startTime, today)) {
            // Filter by section
            if (session.section.isEmpty ||
                profile.sectionNames.contains(session.section)) {
              todaySessions.add((course, session));
            }
          }
        }
      }
      return todaySessions;
    });
  },
);

final coursesRepositoryProvider = Provider<CoursesRepository>((ref) {
  return CoursesRepository(
    FirebaseFirestore.instance,
    ref.read(notificationsRepositoryProvider),
  );
});

class CoursesRepository {
  final FirebaseFirestore _firestore;
  final NotificationsRepository _notificationsRepo;

  CoursesRepository(this._firestore, this._notificationsRepo);

  CollectionReference<Map<String, dynamic>> get _coursesRef =>
      _firestore.collection('courses');

  Future<String> createCourse({
    required String name,
    required String courseCode,
    required String levelCode,
    String? instructorId,
  }) async {
    final docRef = _coursesRef.doc();
    final course = Course(
      id: docRef.id,
      name: name,
      courseCode: courseCode,
      levelCode: levelCode,
      instructorId: instructorId,
      sessions: defaultSessions,
    );

    await docRef.set(course.toFirebase());
    return docRef.id;
  }

  Future<void> updateCourse({required Course course}) async {
    await _coursesRef
        .doc(course.id)
        .set(course.toFirebase(), SetOptions(merge: true));
  }

  Future<void> updateAttendanceStatus({
    required String courseId,
    required String sessionId,
    required String userId,
    required ExcuseStatus status,
  }) async {
    final doc = await _coursesRef.doc(courseId).get();
    if (!doc.exists) return;

    final course = Course.fromFirebase(doc);
    final sessionIndex = course.sessions.indexWhere((s) => s.id == sessionId);
    if (sessionIndex == -1) return;

    final session = course.sessions[sessionIndex];
    final attendanceIndex = session.attendance.indexWhere(
      (a) => a.userId == userId,
    );
    if (attendanceIndex == -1) return;

    final attendance = session.attendance[attendanceIndex];
    final updatedAttendance = AttendanceModel(
      id: attendance.id,
      userId: attendance.userId,
      attendanceTime: attendance.attendanceTime,
      status: attendance.status,
      excuseStatus: status,
      excuseText: attendance.excuseText,
      excuseType: attendance.excuseType,
      firstHalfAttended: attendance.firstHalfAttended,
      secondHalfAttended: attendance.secondHalfAttended,
    );

    final updatedSessions = List<Session>.from(course.sessions);
    final updatedAttendanceList = List<AttendanceModel>.from(
      session.attendance,
    );
    updatedAttendanceList[attendanceIndex] = updatedAttendance;

    updatedSessions[sessionIndex] = Session(
      id: session.id,
      startTime: session.startTime,
      endTime: session.endTime,
      status: session.status,
      code: session.code,
      attendance: updatedAttendanceList,
      recordMethod: session.recordMethod,
      splitPercentage: session.splitPercentage,
      section: session.section,
      room: session.room,
    );

    await _coursesRef.doc(courseId).update({
      'sessions': updatedSessions.map((s) => (s).toFirebase()).toList(),
    });

    // Send notification to student
    final dateStr = DateFormat('MMM d').format(session.startTime);
    final statusStr = status == ExcuseStatus.approved ? 'Approved' : 'Declined';
    await _notificationsRepo.addNotification(
      NotificationModel(
        id: '',
        userId: userId,
        title: 'Excuse $statusStr',
        message: 'Your excuse for ${course.name} on $dateStr has been $statusStr.',
        time: DateTime.now(),
        isRead: false,
      ),
    );
  }

  Future<void> submitExcuse({
    required String courseId,
    required String sessionId,
    required String userId,
    required String excuseText,
    required ExcuseType excuseType,
  }) async {
    final doc = await _coursesRef.doc(courseId).get();
    if (!doc.exists) return;

    final course = Course.fromFirebase(doc);
    final sessionIndex = course.sessions.indexWhere((s) => s.id == sessionId);
    if (sessionIndex == -1) return;

    final session = course.sessions[sessionIndex];
    final attendanceIndex = session.attendance.indexWhere(
      (a) => a.userId == userId,
    );

    final updatedSessions = List<Session>.from(course.sessions);
    final updatedAttendanceList = List<AttendanceModel>.from(
      session.attendance,
    );

    if (attendanceIndex == -1) {
      final newAttendance = AttendanceModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        attendanceTime: DateTime.now(),
        status: AttendanceStatus.absent,
        excuseStatus: ExcuseStatus.underReview,
        excuseText: excuseText,
        excuseType: excuseType,
      );
      updatedAttendanceList.add(newAttendance);
    } else {
      final attendance = session.attendance[attendanceIndex];
      final updatedAttendance = AttendanceModel(
        id: attendance.id,
        userId: attendance.userId,
        attendanceTime: attendance.attendanceTime,
        status: attendance.status,
        // Preserve status (should be absent mostly)
        excuseStatus: ExcuseStatus.underReview,
        excuseText: excuseText,
        excuseType: excuseType,
      );
      updatedAttendanceList[attendanceIndex] = updatedAttendance;
    }

    updatedSessions[sessionIndex] = Session(
      id: session.id,
      startTime: session.startTime,
      endTime: session.endTime,
      status: session.status,
      code: session.code,
      attendance: updatedAttendanceList,
      recordMethod: session.recordMethod,
      splitPercentage: session.splitPercentage,
      section: session.section,
      room: session.room,
    );

    await _coursesRef.doc(courseId).update({
      'sessions': updatedSessions.map((s) => s.toFirebase()).toList(),
    });

    // Send notification to instructor
    if (course.instructorId != null) {
      final studentDoc = await _firestore.collection('profiles').doc(userId).get();
      String studentName = "A student";
      if (studentDoc.exists) {
        final profile = Profile.fromFirebase(studentDoc);
        studentName = "${profile.firstName} ${profile.lastName}";
      }

      await _notificationsRepo.addNotification(
        NotificationModel(
          id: '',
          userId: course.instructorId!,
          title: 'New Excuse Submitted',
          message: '$studentName submitted an excuse for ${course.name}.',
          time: DateTime.now(),
          isRead: false,
        ),
      );
    }
  }

  Future<void> updateSessionRecordMethod({
    required String courseId,
    required String sessionId,
    required RecordMethod recordMethod,
  }) async {
    final doc = await _coursesRef.doc(courseId).get();
    if (!doc.exists) return;

    final course = Course.fromFirebase(doc);
    final sessionIndex = course.sessions.indexWhere((s) => s.id == sessionId);
    if (sessionIndex == -1) return;

    final session = course.sessions[sessionIndex];

    final updatedSessions = List<Session>.from(course.sessions);
    updatedSessions[sessionIndex] = Session(
      id: session.id,
      startTime: session.startTime,
      endTime: session.endTime,
      status: session.status,
      code: session.code,
      attendance: session.attendance,
      recordMethod: recordMethod,
      splitPercentage: session.splitPercentage,
      section: session.section,
      room: session.room,
    );

    await _coursesRef.doc(courseId).update({
      'sessions': updatedSessions.map((s) => s.toFirebase()).toList(),
    });
  }

  Future<void> updateSessionSplitPercentage({
    required String courseId,
    required String sessionId,
    required double splitPercentage,
  }) async {
    final doc = await _coursesRef.doc(courseId).get();
    if (!doc.exists) return;

    final course = Course.fromFirebase(doc);
    final sessionIndex = course.sessions.indexWhere((s) => s.id == sessionId);
    if (sessionIndex == -1) return;

    final session = course.sessions[sessionIndex];

    final updatedSessions = List<Session>.from(course.sessions);
    updatedSessions[sessionIndex] = Session(
      id: session.id,
      startTime: session.startTime,
      endTime: session.endTime,
      status: session.status,
      code: session.code,
      attendance: session.attendance,
      recordMethod: session.recordMethod,
      splitPercentage: splitPercentage,
      section: session.section,
      room: session.room,
    );

    await _coursesRef.doc(courseId).update({
      'sessions': updatedSessions.map((s) => s.toFirebase()).toList(),
    });
  }

  Future<void> updateStudentAttendanceStatus({
    required String courseId,
    required String sessionId,
    required String userId,
    required AttendanceStatus status,
    bool isAutoScan = false,
  }) async {
    final doc = await _coursesRef.doc(courseId).get();
    if (!doc.exists) return;

    final course = Course.fromFirebase(doc);
    final sessionIndex = course.sessions.indexWhere((s) => s.id == sessionId);
    if (sessionIndex == -1) return;

    final session = course.sessions[sessionIndex];
    final attendanceIndex = session.attendance.indexWhere(
      (a) => a.userId == userId,
    );

    final updatedSessions = List<Session>.from(course.sessions);
    final updatedAttendanceList = List<AttendanceModel>.from(
      session.attendance,
    );

    bool newFirstHalf = false;
    bool newSecondHalf = false;
    AttendanceStatus finalStatus = status;

    if (attendanceIndex != -1 && !isAutoScan) {
      final attendance = session.attendance[attendanceIndex];
      newFirstHalf = attendance.firstHalfAttended;
      newSecondHalf = attendance.secondHalfAttended;
    }

    if (isAutoScan) {
      final now = DateTime.now();
      final duration = session.endTime.difference(session.startTime);
      final threshold = session.startTime.add(
        Duration(
          milliseconds:
              (duration.inMilliseconds * (session.splitPercentage / 100))
                  .round(),
        ),
      );
      final isFirstHalf = now.isBefore(threshold);

      if (attendanceIndex != -1) {
        final attendance = session.attendance[attendanceIndex];
        newFirstHalf = attendance.firstHalfAttended || isFirstHalf;
        newSecondHalf = attendance.secondHalfAttended || !isFirstHalf;
      } else {
        newFirstHalf = isFirstHalf;
        newSecondHalf = !isFirstHalf;
      }

      if (newFirstHalf && newSecondHalf) {
        finalStatus = AttendanceStatus.present;
      } else if (newFirstHalf) {
        finalStatus = AttendanceStatus.partial;
      } else if (newSecondHalf) {
        finalStatus = AttendanceStatus.late;
      } else {
        finalStatus = AttendanceStatus.absent;
      }
    } else {
      if (status == AttendanceStatus.present) {
        newFirstHalf = true;
        newSecondHalf = true;
      } else if (status == AttendanceStatus.absent) {
        newFirstHalf = false;
        newSecondHalf = false;
      }
    }

    if (attendanceIndex == -1) {
      // Create new attendance record
      final newAttendance = AttendanceModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        attendanceTime: DateTime.now(),
        status: finalStatus,
        excuseStatus: ExcuseStatus.missing,
        excuseType: ExcuseType.text,
        firstHalfAttended: newFirstHalf,
        secondHalfAttended: newSecondHalf,
      );
      updatedAttendanceList.add(newAttendance);
    } else {
      // Update existing attendance
      final attendance = session.attendance[attendanceIndex];
      final updatedAttendance = AttendanceModel(
        id: attendance.id,
        userId: attendance.userId,
        attendanceTime: DateTime.now(),
        status: finalStatus,
        excuseStatus: attendance.excuseStatus,
        excuseText: attendance.excuseText,
        excuseType: attendance.excuseType,
        firstHalfAttended: newFirstHalf,
        secondHalfAttended: newSecondHalf,
      );
      updatedAttendanceList[attendanceIndex] = updatedAttendance;
    }

    updatedSessions[sessionIndex] = Session(
      id: session.id,
      startTime: session.startTime,
      endTime: session.endTime,
      status: session.status,
      code: session.code,
      attendance: updatedAttendanceList,
      recordMethod: session.recordMethod,
      splitPercentage: session.splitPercentage,
      section: session.section,
      room: session.room,
    );

    await _coursesRef.doc(courseId).update({
      'sessions': updatedSessions.map((s) => s.toFirebase()).toList(),
    });
  }

  Future<void> bulkUpdateAttendance({
    required String courseId,
    required String sessionId,
    required Map<String, AttendanceStatus> updates,
  }) async {
    final doc = await _coursesRef.doc(courseId).get();
    if (!doc.exists) return;

    final course = Course.fromFirebase(doc);
    final sessionIndex = course.sessions.indexWhere((s) => s.id == sessionId);
    if (sessionIndex == -1) return;

    final session = course.sessions[sessionIndex];
    final updatedAttendanceList = List<AttendanceModel>.from(session.attendance);

    updates.forEach((userId, status) {
      final attendanceIndex = updatedAttendanceList.indexWhere(
        (a) => a.userId == userId,
      );

      bool firstHalf = false;
      bool secondHalf = false;
      if (status == AttendanceStatus.present) {
        firstHalf = true;
        secondHalf = true;
      } else if (status == AttendanceStatus.partial) {
        firstHalf = true;
        secondHalf = false;
      } else if (status == AttendanceStatus.late) {
        firstHalf = false;
        secondHalf = true;
      }

      if (attendanceIndex == -1) {
        updatedAttendanceList.add(
          AttendanceModel(
            id: DateTime.now().millisecondsSinceEpoch.toString() + userId,
            userId: userId,
            attendanceTime: DateTime.now(),
            status: status,
            excuseStatus: ExcuseStatus.missing,
            excuseType: ExcuseType.text,
            firstHalfAttended: firstHalf,
            secondHalfAttended: secondHalf,
          ),
        );
      } else {
        final attendance = updatedAttendanceList[attendanceIndex];
        updatedAttendanceList[attendanceIndex] = AttendanceModel(
          id: attendance.id,
          userId: attendance.userId,
          attendanceTime: DateTime.now(),
          status: status,
          excuseStatus: attendance.excuseStatus,
          excuseText: attendance.excuseText,
          excuseType: attendance.excuseType,
          firstHalfAttended: firstHalf,
          secondHalfAttended: secondHalf,
        );
      }
    });

    final updatedSessions = List<Session>.from(course.sessions);
    updatedSessions[sessionIndex] = Session(
      id: session.id,
      startTime: session.startTime,
      endTime: session.endTime,
      status: session.status,
      code: session.code,
      attendance: updatedAttendanceList,
      recordMethod: session.recordMethod,
      splitPercentage: session.splitPercentage,
      section: session.section,
      room: session.room,
    );

    await _coursesRef.doc(courseId).update({
      'sessions': updatedSessions.map((s) => s.toFirebase()).toList(),
    });
  }

  Future<void> addSession(String courseId, Session session) async {
    final doc = await _coursesRef.doc(courseId).get();
    if (!doc.exists) return;
    final course = Course.fromFirebase(doc);
    final updatedSessions = List<Session>.from(course.sessions)..add(session);
    await _coursesRef.doc(courseId).update({
      'sessions': updatedSessions.map((s) => s.toFirebase()).toList(),
    });
  }

  Future<void> updateSession(String courseId, Session session) async {
    final doc = await _coursesRef.doc(courseId).get();
    if (!doc.exists) return;
    final course = Course.fromFirebase(doc);
    final index = course.sessions.indexWhere((s) => s.id == session.id);
    if (index == -1) return;
    final oldSession = course.sessions[index];
    final updatedSessions = List<Session>.from(course.sessions);
    updatedSessions[index] = session;
    await _coursesRef.doc(courseId).update({
      'sessions': updatedSessions.map((s) => s.toFirebase()).toList(),
    });

    // Notify students if status changed to cancelled or online
    if (session.status != oldSession.status &&
        (session.status == SessionStatus.cancelled ||
            session.status == SessionStatus.online)) {
      _notifyStudentsOfSessionChange(course, session);
    }
  }

  Future<void> _notifyStudentsOfSessionChange(
    Course course,
    Session session,
  ) async {
    final statusStr = session.status == SessionStatus.cancelled
        ? 'CANCELLED'
        : 'moved ONLINE';
    final dateStr = DateFormat('EEEE, MMM d').format(session.startTime);

    // Fetch students in this level
    final snap = await _firestore
        .collection('profiles')
        .where('role', isEqualTo: UserRole.student.name)
        .where('levelCode', isEqualTo: course.levelCode)
        .get();

    final students = snap.docs.map((d) => Profile.fromFirebase(d)).toList();

    // Filter by section if session has one
    final targetStudents = session.section.isEmpty
        ? students
        : students
            .where((s) => s.sectionNames.contains(session.section))
            .toList();

    for (final student in targetStudents) {
      await _notificationsRepo.addNotification(
        NotificationModel(
          id: '',
          userId: student.id,
          title: 'Class ${session.status.name.toUpperCase()}',
          message: 'The class ${course.name} on $dateStr has been $statusStr.',
          time: DateTime.now(),
          isRead: false,
        ),
      );
    }
  }

  Future<void> deleteSession(String courseId, String sessionId) async {
    final doc = await _coursesRef.doc(courseId).get();
    if (!doc.exists) return;
    final course = Course.fromFirebase(doc);
    final updatedSessions = course.sessions.where((s) => s.id != sessionId).toList();
    await _coursesRef.doc(courseId).update({
      'sessions': updatedSessions.map((s) => s.toFirebase()).toList(),
    });
  }

  Future<void> deleteCourse(String courseId) async {
    await _coursesRef.doc(courseId).delete();
  }
}
