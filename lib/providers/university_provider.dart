import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

// ─── Provider ─────────────────────────────────────────────────────────────────
final rtdbProvider = Provider<FirebaseDatabase>((ref) {
  return FirebaseDatabase.instanceFor(
    app: FirebaseDatabase.instance.app,
    databaseURL: 'https://ipresent-fb-default-rtdb.firebaseio.com/',
  );
});

final universitiesStreamProvider = StreamProvider<List<University>>((ref) {
  final db = ref.watch(rtdbProvider);
  return db.ref('universities').onValue.map((event) {
    final data = event.snapshot.value as Map<dynamic, dynamic>?;
    if (data == null) return [];
    return data.entries.map((uniEntry) {
      final uniCode = uniEntry.key as String;
      final uniData = uniEntry.value as Map<dynamic, dynamic>;
      final programmesData =
          uniData['programmes'] as Map<dynamic, dynamic>? ?? {};
      final programmes = programmesData.entries.map((progEntry) {
        final progCode = progEntry.key as String;
        final progData = progEntry.value as Map<dynamic, dynamic>;
        final levelsData = progData['levels'] as Map<dynamic, dynamic>? ?? {};
        final levels = levelsData.entries.map((lvlEntry) {
          return UniversityLevel(
            code: lvlEntry.key as String,
            name: lvlEntry.key as String,
          );
        }).toList();
        return Programme(
          code: progCode,
          name: progData['name'] as String? ?? progCode,
          levels: levels,
        );
      }).toList();
      return University(
        code: uniCode,
        name: uniData['name'] as String? ?? uniCode,
        programmes: programmes,
      );
    }).toList();
  });
});

// Flat list of all level codes for dropdowns
final allLevelCodesProvider = Provider<List<String>>((ref) {
  final asyncUnis = ref.watch(universitiesStreamProvider);
  final unis = asyncUnis.value ?? [];

  final codes = <String>[];

  for (final u in unis) {
    for (final p in u.programmes) {
      for (final l in p.levels) {
        codes.add('${u.code}/${p.code}/${l.code}');
      }
    }
  }

  return codes;
});
