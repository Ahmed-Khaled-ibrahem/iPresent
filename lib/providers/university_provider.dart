import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/level_model.dart';
import '../models/programe_model.dart';
import '../models/university_model.dart';

// ─── Provider ─────────────────────────────────────────────────────────────────
final rtdbProvider = Provider<FirebaseDatabase>((ref) {
  return FirebaseDatabase.instance;
});

final universitiesProvider = FutureProvider<List<University>>((ref) async {
  final db = ref.watch(rtdbProvider);
  final refDb = db.ref('universities');

  List<University> parse(dynamic raw) {
    final data = raw as Map<dynamic, dynamic>?;
    if (data == null) return [];

    return data.entries.map((uniEntry) {
      final uniCode = uniEntry.key as String;
      final uniData = Map<dynamic, dynamic>.from(uniEntry.value);

      final programmesData =
          uniData['programmes'] as Map<dynamic, dynamic>? ?? {};

      final programmes = programmesData.entries.map((progEntry) {
        final progCode = progEntry.key as String;
        final progData = Map<dynamic, dynamic>.from(progEntry.value);

        final levelsData = progData['levels'] as Map<dynamic, dynamic>? ?? {};

        final levels = levelsData.entries.map((lvlEntry) {
          final List<String> courses =
              (lvlEntry.value['courses'] as List? ?? []).cast<String>();
          return Level(
            code: lvlEntry.key as String,
            name: lvlEntry.key as String,
            courseIds: courses,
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
  }

  final snapshot = await refDb.get();
  return parse(snapshot.value);
});

final allLevelCodesProvider = FutureProvider<List<String>>((ref) async {
  final unis = await ref.watch(universitiesProvider.future);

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

Map<String, String?> getLevelInfo(String code, List<University> universities) {
  final parts = code.split('/');
  if (parts.length != 3) return {};

  final uniCode = parts[0];
  final progCode = parts[1];
  final levelCode = parts[2];

  for (final u in universities) {
    if (u.code == uniCode) {
      for (final p in u.programmes) {
        if (p.code == progCode) {
          for (final l in p.levels) {
            if (l.code == levelCode) {
              return {
                'university': u.name,
                'programme': p.name,
                'level': l.name,
              };
            }
          }
        }
      }
    }
  }

  return {};
}
