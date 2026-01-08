const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

/**
 * Cloud Function che invia una push notification quando viene creata
 * una nuova notifica nella subcollection users/{userId}/notifiche
 */
exports.sendPushNotification = functions.firestore
  .document("users/{userId}/notifiche/{notificaId}")
  .onCreate(async (snap, context) => {
    const notifica = snap.data();
    const userId = context.params.userId;

    // Recupera il token FCM dell'utente
    const userDoc = await admin.firestore()
      .collection("users")
      .doc(userId)
      .get();

    const fcmToken = userDoc.data()?.fcmToken;

    if (!fcmToken) {
      console.log(`Nessun token FCM per utente ${userId}`);
      return null;
    }

    // Crea il messaggio push
    const message = {
      notification: {
        title: notifica.titolo || "Nuova notifica",
        body: notifica.messaggio || "",
      },
      data: {
        tipo: notifica.tipo || "generale",
        notificaId: context.params.notificaId,
        ...(notifica.prenotazioneId && { prenotazioneId: notifica.prenotazioneId }),
      },
      token: fcmToken,
      apns: {
        payload: {
          aps: {
            badge: 1,
            sound: "default",
          },
        },
      },
    };

    try {
      await admin.messaging().send(message);
      console.log(`Push inviata a utente ${userId}`);
      return { success: true };
    } catch (error) {
      console.error("Errore invio push:", error);
      
      // Se il token non è valido, rimuovilo
      if (error.code === "messaging/registration-token-not-registered") {
        await admin.firestore()
          .collection("users")
          .doc(userId)
          .update({ fcmToken: admin.firestore.FieldValue.delete() });
      }
      
      return { success: false, error: error.message };
    }
  });
