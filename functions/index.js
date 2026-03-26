const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

/**
 * Send a push notification and save it to the notifications collection.
 * Data: { userId, title, message }
 */
exports.sendNotificationToUser = functions.https.onCall(async (data, context) => {
    // 1. Check if user is authenticated
    if (!context.auth) {
        throw new functions.https.HttpsError('unauthenticated', 'The function must be called while authenticated.');
    }

    const { userId, title, message } = data;

    if (!userId || !title || !message) {
        throw new functions.https.HttpsError('invalid-argument', 'Missing required fields: userId, title, message.');
    }

    try {
        // 2. Add to Firestore 'notifications' collection
        await admin.firestore().collection('notifications').add({
            userId,
            title,
            message,
            time: admin.firestore.FieldValue.serverTimestamp(),
            isRead: false
        });

        // 3. Get user's FCM token from profile
        const profileSnap = await admin.firestore().collection('profiles').doc(userId).get();
        const fcmToken = profileSnap.data()?.fcmToken;

        if (fcmToken) {
            // 4. Send Firebase Cloud Message
            const payload = {
                token: fcmToken,
                notification: {
                    title: title,
                    body: message
                },
                android: {
                    priority: 'high',
                    notification: {
                        channelId: 'high_importance_channel'
                    }
                }
            };
            await admin.messaging().send(payload);
        }

        return { success: true };
    } catch (error) {
        console.error('Error sending notification:', error);
        throw new functions.https.HttpsError('internal', error.message);
    }
});
