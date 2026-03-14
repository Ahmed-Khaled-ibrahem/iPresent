// ─── Models ───────────────────────────────────────────────────────────────────
class UniversityLevel {
  final String code;
  final String name;

  UniversityLevel({required this.code, required this.name});
}

class Programme {
  final String code;
  final String name;
  final List<UniversityLevel> levels;

  Programme({required this.code, required this.name, required this.levels});
}

class University {
  final String code;
  final String name;
  final List<Programme> programmes;

  University({
    required this.code,
    required this.name,
    required this.programmes,
  });
}
