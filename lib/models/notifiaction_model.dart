class NotificationModel {
  const NotificationModel({
    required this.message,
    required this.time,
    required this.isRead,
  });

  final String message;
  final String time;
  final bool isRead;
}