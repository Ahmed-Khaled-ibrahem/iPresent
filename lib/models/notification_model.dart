import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  final String id;
  final String userId;
  final String title;
  final String message;
  final DateTime time;
  final bool isRead;

  const NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.time,
    required this.isRead,
  });

  Map<String, dynamic> toFirebase() {
    return {
      'userId': userId,
      'title': title,
      'message': message,
      'time': Timestamp.fromDate(time),
      'isRead': isRead,
    };
  }

  factory NotificationModel.fromFirebase(DocumentSnapshot<Map<String, dynamic>> doc) {
    final map = doc.data() ?? <String, dynamic>{};
    return NotificationModel(
      id: doc.id,
      userId: (map['userId'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      message: (map['message'] as String?) ?? '',
      time: (map['time'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: (map['isRead'] as bool?) ?? false,
    );
  }
}