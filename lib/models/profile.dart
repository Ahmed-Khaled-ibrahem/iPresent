import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { student, instructor, admin }

class Profile {
  String id;
  UserRole role;
  String email;
  String? firstName;
  String? lastName;
  String? profilePictureUrl;
  String? universityId;
  DateTime createdAt;
  DateTime updatedAt;
  String? phoneId;
  String? phoneModel;
  DateTime? lastTimeReLinked;
  String? levelCode;
  String? fcmToken;
  List<String> sectionNames;

  Profile({
    required this.id,
    required this.role,
    required this.email,
    this.firstName,
    this.lastName,
    this.profilePictureUrl,
    this.universityId,
    required this.createdAt,
    required this.updatedAt,
    this.phoneId,
    this.phoneModel,
    this.lastTimeReLinked,
    this.levelCode,
    this.fcmToken,
    this.sectionNames = const [],
  });

  Map<String, dynamic> toFirebase() {
    return {
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'profilePictureUrl': profilePictureUrl,
      'role': role.name,
      'id': id,
      'universityId': universityId,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'phoneId': phoneId,
      'phoneModel': phoneModel,
      'lastTimeReLinked': lastTimeReLinked == null
          ? null
          : Timestamp.fromDate(lastTimeReLinked!),
      'levelCode': levelCode,
      'fcmToken': fcmToken,
      'sectionNames': sectionNames,
    };
  }

  factory Profile.fromFirebase(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>;
    return Profile(
      id: doc.id,
      email: map['email'],
      firstName: map['firstName'],
      lastName: map['lastName'],
      profilePictureUrl: map['profilePictureUrl'],
      role: UserRole.values.firstWhere(
        (e) => e.name == map['role'],
        orElse: () => UserRole.student,
      ),
      universityId: map['universityId'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
      phoneId: map['phoneId'],
      phoneModel: map['phoneModel'],
      lastTimeReLinked: map['lastTimeReLinked'] == null
          ? null
          : (map['lastTimeReLinked'] as Timestamp).toDate(),
      levelCode: map['levelCode'],
      fcmToken: map['fcmToken'],
      sectionNames: (map['sectionNames'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );
  }
}
