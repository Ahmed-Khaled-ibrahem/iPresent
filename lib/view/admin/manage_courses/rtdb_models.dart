// models/rtdb_models.dart

/// A scheduled class entry inside a course
class CourseClass {
  final int index;
  final String dateTimeIso; // "2026-06-26T00:00:00Z"

  CourseClass({required this.index, required this.dateTimeIso});

  DateTime get dateTime => DateTime.parse(dateTimeIso);

  factory CourseClass.fromEntry(int idx, dynamic value) {
    return CourseClass(
      index: idx,
      dateTimeIso: value is String ? value : value.toString(),
    );
  }

  String toValue() => dateTimeIso;
}

/// A course stored at __courses__/<courseId>
class RtdbCourse {
  final String id;
  final String name;
  final List<CourseClass> classes;

  RtdbCourse({
    required this.id,
    required this.name,
    required this.classes,
  });

  factory RtdbCourse.fromSnapshot(String key, dynamic data) {
    final map = data as Map<dynamic, dynamic>? ?? {};
    final rawClasses = map['classes'];
    List<CourseClass> classes = [];

    if (rawClasses is Map) {
      rawClasses.forEach((k, v) {
        final idx = int.tryParse(k.toString()) ?? 0;
        classes.add(CourseClass.fromEntry(idx, v));
      });
      classes.sort((a, b) => a.index.compareTo(b.index));
    } else if (rawClasses is List) {
      for (int i = 0; i < rawClasses.length; i++) {
        if (rawClasses[i] != null) {
          classes.add(CourseClass.fromEntry(i, rawClasses[i]));
        }
      }
    }

    return RtdbCourse(
      id: key,
      name: map['name'] as String? ?? key,
      classes: classes,
    );
  }

  Map<String, dynamic> toMap() {
    final classMap = <String, dynamic>{};
    for (final c in classes) {
      classMap[c.index.toString()] = c.toValue();
    }
    return {
      'name': name,
      'classes': classMap,
    };
  }
}

/// A level inside a programme
class RtdbLevel {
  final String code;
  final String name;
  final List<String> courseIds; // assigned course IDs

  RtdbLevel({
    required this.code,
    required this.name,
    required this.courseIds,
  });

  factory RtdbLevel.fromSnapshot(String key, dynamic data) {
    final map = data as Map<dynamic, dynamic>? ?? {};
    List<String> courses = [];
    final rawCourses = map['courses'];
    if (rawCourses is List) {
      courses = rawCourses
          .where((e) => e != null)
          .map((e) => e.toString())
          .toList();
    } else if (rawCourses is Map) {
      courses = rawCourses.values
          .where((e) => e != null)
          .map((e) => e.toString())
          .toList();
    }
    return RtdbLevel(
      code: key,
      name: map['name'] as String? ?? key,
      courseIds: courses,
    );
  }

  Map<String, dynamic> toMap() {
    final coursesMap = <String, dynamic>{};
    for (int i = 0; i < courseIds.length; i++) {
      coursesMap[i.toString()] = courseIds[i];
    }
    return {
      'name': name,
      if (courseIds.isNotEmpty) 'courses': coursesMap,
    };
  }
}

/// A programme inside a university
class RtdbProgramme {
  final String code;
  final String name;
  final List<RtdbLevel> levels;

  RtdbProgramme({
    required this.code,
    required this.name,
    required this.levels,
  });

  factory RtdbProgramme.fromSnapshot(String key, dynamic data) {
    final map = data as Map<dynamic, dynamic>? ?? {};
    List<RtdbLevel> levels = [];
    final rawLevels = map['levels'];
    if (rawLevels is Map) {
      rawLevels.forEach((k, v) {
        levels.add(RtdbLevel.fromSnapshot(k.toString(), v));
      });
    }
    return RtdbProgramme(
      code: key,
      name: map['name'] as String? ?? key,
      levels: levels,
    );
  }

  Map<String, dynamic> toMap() {
    final levelsMap = <String, dynamic>{};
    for (final l in levels) {
      levelsMap[l.code] = l.toMap();
    }
    return {
      'name': name,
      if (levels.isNotEmpty) 'levels': levelsMap,
    };
  }
}

/// A university
class RtdbUniversity {
  final String code;
  final String name;
  final List<RtdbProgramme> programmes;

  RtdbUniversity({
    required this.code,
    required this.name,
    required this.programmes,
  });

  factory RtdbUniversity.fromSnapshot(String key, dynamic data) {
    final map = data as Map<dynamic, dynamic>? ?? {};
    List<RtdbProgramme> programmes = [];
    final rawProgs = map['programmes'];
    if (rawProgs is Map) {
      rawProgs.forEach((k, v) {
        programmes.add(RtdbProgramme.fromSnapshot(k.toString(), v));
      });
    }
    return RtdbUniversity(
      code: key,
      name: map['name'] as String? ?? key,
      programmes: programmes,
    );
  }

  Map<String, dynamic> toMap() {
    final progsMap = <String, dynamic>{};
    for (final p in programmes) {
      progsMap[p.code] = p.toMap();
    }
    return {
      'name': name,
      if (programmes.isNotEmpty) 'programmes': progsMap,
    };
  }
}
