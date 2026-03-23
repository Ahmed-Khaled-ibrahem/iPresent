import 'package:ipresent/models/programe_model.dart';

class University {
  final String code;
  final String name;
  final List<Programme> programmes;

  University({
    required this.code,
    required this.name,
    required this.programmes,
  });

  factory University.fromSnapshot(String key, dynamic data) {
    final map = data as Map<dynamic, dynamic>? ?? {};
    List<Programme> programmes = [];
    final rawProgs = map['programmes'];
    if (rawProgs is Map) {
      rawProgs.forEach((k, v) {
        programmes.add(Programme.fromSnapshot(k.toString(), v));
      });
    }
    return University(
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