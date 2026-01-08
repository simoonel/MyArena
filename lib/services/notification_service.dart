import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Service per gestire Firebase Cloud Messaging e notifiche in-app
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Inizializza FCM: richiede permessi e salva il token
  Future<void> initialize() async {
    // Richiedi permessi (necessario per iOS)
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      debugPrint('🔔 Permessi notifiche concessi');
      await _saveToken();
      _listenToTokenRefresh();
      _setupForegroundHandler();
    } else {
      debugPrint('🚫 Permessi notifiche negati');
    }
  }

  /// Salva il token FCM nel documento utente
  Future<void> _saveToken() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final token = await _messaging.getToken();
      if (token != null) {
        await _firestore.collection('users').doc(user.uid).update({
          'fcmToken': token,
          'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
        });
        debugPrint('🔔 FCM Token salvato: ${token.substring(0, 20)}...');
      }
    } catch (e) {
      debugPrint('❌ Errore salvataggio token: $e');
    }
  }

  /// Ascolta refresh del token e lo aggiorna
  void _listenToTokenRefresh() {
    _messaging.onTokenRefresh.listen((newToken) async {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).update({
          'fcmToken': newToken,
          'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
        });
        debugPrint('🔔 FCM Token aggiornato');
      }
    });
  }

  /// Gestisce le notifiche in foreground (quando l'app è aperta)
  void _setupForegroundHandler() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('🔔 Notifica foreground: ${message.notification?.title}');
      // Le notifiche sono già salvate in Firestore, quindi verranno
      // mostrate automaticamente in NotificheScreen
    });
  }

  /// Salva una notifica nel database per un utente specifico
  /// Usato per creare la notifica che l'admin vedrà in NotificheScreen
  static Future<void> saveNotificationToFirestore({
    required String userId,
    required String titolo,
    required String messaggio,
    String? tipo,
    String? prenotazioneId,
  }) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('notifiche')
        .add({
      'titolo': titolo,
      'messaggio': messaggio,
      'data': FieldValue.serverTimestamp(),
      'letta': false,
      'tipo': tipo ?? 'generale',
      if (prenotazioneId != null) 'prenotazioneId': prenotazioneId,
    });
  }

  /// Recupera il token FCM di un utente (per inviare push)
  static Future<String?> getFcmToken(String userId) async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .get();
    return doc.data()?['fcmToken'];
  }
}
