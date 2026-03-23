class NotificationModel {
  final String message;
  final String time;
  final bool isRead;

  const NotificationModel({
    required this.message,
    required this.time,
    required this.isRead,
  });
}