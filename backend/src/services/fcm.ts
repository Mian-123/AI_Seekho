import { messaging, db } from '../config/firebase';

export const sendNotification = async (userId: string, title: string, body: string, data: any) => {
  try {
    // Store in firestore notifications
    await db.collection('notifications').add({
      userId,
      title,
      body,
      data,
      status: 'PENDING',
      createdAt: new Date().toISOString()
    });

    // In a real scenario, fetch user FCM token here
    // const userDoc = await db.collection('users').doc(userId).get();
    // const fcmToken = userDoc.data()?.fcmToken;
    // if(fcmToken) { await messaging.send({ token: fcmToken, notification: { title, body }, data }); }
    
    console.log(`FCM notification simulated for ${userId}: ${title}`);
  } catch (error) {
    console.error('FCM Error:', error);
  }
};
