import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/helpers/logs/log_app.dart';
import '../core/services/notification_service.dart';
import '../models/notification_model.dart';

// Track shown notifications to avoid duplicates
final _shownNotificationIds = <String>{};

final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

final notificationsStreamProvider = StreamProvider<List<NotificationModel>>((
  ref,
) {
  final userAsync = ref.watch(authStateProvider);
  final user = userAsync.value;
  
  if (user == null) return const Stream.empty();

  return FirebaseFirestore.instance
      .collection('notifications')
      .where('userId', isEqualTo: user.uid)
      .orderBy('time', descending: true)
      .snapshots()
      .map(
        (snap) =>
            snap.docs.map((d) => NotificationModel.fromFirebase(d)).toList(),
      )
      .handleError((error) {
        logApp('Error in notifications stream: $error');
      });
});

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final notificationsAsync = ref.watch(notificationsStreamProvider);
  return notificationsAsync.maybeWhen(
    data: (notifications) => notifications.where((n) => !n.isRead).length,
    orElse: () => 0,
  );
});

final notificationsRepositoryProvider = Provider<NotificationsRepository>((
  ref,
) {
  return NotificationsRepository(FirebaseFirestore.instance);
});

// Provider to handle local notifications for new Firestore notifications
final localNotificationsHandlerProvider = Provider<void>((ref) {
  ref.listen(notificationsStreamProvider, (previous, next) {
    next.when(
      data: (notifications) {
        final now = DateTime.now();
        for (final notification in notifications) {
          if (!notification.isRead &&
              !_shownNotificationIds.contains(notification.id)) {
            final timeDiff = now.difference(notification.time);
            if (timeDiff.inSeconds <= 30) {
              _shownNotificationIds.add(notification.id);
              NotificationService.showLocalNotification(
                id: notification.id.hashCode,
                title: notification.title,
                body: notification.message,
                payload: notification.id,
              );
            }
          }
        }
      },
      loading: () {},
      error: (error, stack) {},
    );
  });
});

class NotificationsRepository {
  final FirebaseFirestore _firestore;

  NotificationsRepository(this._firestore);

  Future<void> markAsRead(String notificationId) async {
    await _firestore.collection('notifications').doc(notificationId).update({
      'isRead': true,
    });
  }

  Future<void> markAllAsRead(String userId) async {
    final batch = _firestore.batch();
    final unseen = await _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();

    for (final doc in unseen.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  Future<void> addNotification(NotificationModel notification) async {
    await _firestore.collection('notifications').add(notification.toFirebase());
  }

  Future<void> deleteNotification(String notificationId) async {
    await _firestore.collection('notifications').doc(notificationId).delete();
  }

  Future<void> deleteAllNotifications(String userId) async {
    final batch = _firestore.batch();
    final allNotifications = await _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .get();

    for (final doc in allNotifications.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
