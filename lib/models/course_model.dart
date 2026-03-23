import 'course_class_model.dart';

class Course {
  final String id;
  final String name;
  final List<CourseClass> classes;

  Course({required this.id, required this.name, required this.classes});

  factory Course.fromSnapshot(String key, dynamic data) {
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

    return Course(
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
    return {'name': name, 'classes': classMap};
  }
}
