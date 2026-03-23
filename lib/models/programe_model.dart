import 'level_model.dart';

class Programme {
  final String code;
  final String name;
  final List<Level> levels;

  Programme({
    required this.code,
    required this.name,
    required this.levels,
  });

  factory Programme.fromSnapshot(String key, dynamic data) {
    final map = data as Map<dynamic, dynamic>? ?? {};
    List<Level> levels = [];
    final rawLevels = map['levels'];
    if (rawLevels is Map) {
      rawLevels.forEach((k, v) {
        levels.add(Level.fromSnapshot(k.toString(), v));
      });
    }
    return Programme(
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