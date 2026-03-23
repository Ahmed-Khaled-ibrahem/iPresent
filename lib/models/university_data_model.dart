import 'package:cloud_firestore/cloud_firestore.dart';

class UniversityDataModel {
  final String id;
  final String name;
  final String universityName;
  final String level;
  final String programme;
  final String degree;

  UniversityDataModel({
    required this.id,
    required this.name,
    required this.universityName,
    required this.level,
    required this.programme,
    required this.degree,
  });

  Map<String, dynamic> toFirebase() {
    return {
      'name': name,
      'universityName': universityName,
      'level': level,
      'programme': programme,
      'degree': degree,
    };
  }

  factory UniversityDataModel.fromFirebase(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data() ?? <String, dynamic>{};
    return UniversityDataModel(
      id: doc.id,
      name: (map['name'] as String?) ?? '',
      universityName: (map['universityName'] as String?) ?? '',
      level: (map['level'] as String?) ?? '',
      programme: (map['programme'] as String?) ?? '',
      degree: (map['degree'] as String?) ?? '',
    );
  }
}
