import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/university_data_model.dart';

final groupsStreamProvider = StreamProvider<List<UniversityDataModel>>((ref) {
  final firestore = FirebaseFirestore.instance;

  return firestore
      .collection('groups')
      .snapshots()
      .map(
        (snap) =>
            snap.docs.map((d) => UniversityDataModel.fromFirebase(d)).toList(),
      );
});

final groupStreamProvider = StreamProvider.family<UniversityDataModel?, String>(
  (ref, groupId) {
    final firestore = FirebaseFirestore.instance;

    return firestore
        .collection('groups')
        .doc(groupId)
        .snapshots()
        .map(
          (doc) => doc.exists ? UniversityDataModel.fromFirebase(doc) : null,
        );
  },
);


final groupsRepositoryProvider = Provider<GroupsRepository>((ref) {
  return GroupsRepository(FirebaseFirestore.instance);
});

class GroupsRepository {
  final FirebaseFirestore _firestore;

  GroupsRepository(this._firestore);

  CollectionReference<Map<String, dynamic>> get _groupsRef =>
      _firestore.collection('groups');

  Future<String> createGroup({
    required String name,
    required String universityName,
    required String level,
    required String programme,
    required String degree,
  }) async {
    final docRef = _groupsRef.doc();
    final group = UniversityDataModel(
      id: docRef.id,
      name: name,
      universityName: universityName,
      level: level,
      programme: programme,
      degree: degree,
    );

    await docRef.set(group.toFirebase());
    return docRef.id;
  }

  Future<void> updateGroup({required UniversityDataModel group}) async {
    await _groupsRef
        .doc(group.id)
        .set(group.toFirebase(), SetOptions(merge: true));
  }

  Future<void> deleteGroup(String groupId) async {
    await _groupsRef.doc(groupId).delete();
  }
}
