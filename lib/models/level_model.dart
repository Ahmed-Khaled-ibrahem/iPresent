class Level {
  final String code;
  final String name;
  final List<String> courseIds; // assigned course IDs

  Level({
    required this.code,
    required this.name,
    required this.courseIds,
  });

  factory Level.fromSnapshot(String key, dynamic data) {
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
    return Level(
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