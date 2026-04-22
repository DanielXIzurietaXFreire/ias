import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import '../screens/event_detail_screen.dart';
import '../models/event.dart';
import 'alert_service.dart';

class NotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static GlobalKey<NavigatorState>? navigatorKey;
  
  static DateTime _startTime = DateTime.now();

  static Future<void> initialize(GlobalKey<NavigatorState> key) async {
    navigatorKey = key;

    // 1. Permisos (Obligatorio para Android 13+)
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      criticalAlert: true,
    );

    // 2. Inicialización Local
    const AndroidInitializationSettings initializationSettingsAndroid = 
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const InitializationSettings initializationSettings = 
        InitializationSettings(android: initializationSettingsAndroid);
    
    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        if (details.payload != null) {
          _handleMessageNavigation(jsonDecode(details.payload!));
        }
      },
    );

    // 3. Crear Canal de ALTA IMPORTANCIA (Para que salte el banner y suene)
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'Notificaciones de Seguridad', 
      description: 'Alertas críticas de cámaras en tiempo real.',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      showBadge: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // 4. Listener de Firestore para detectar eventos "Pendientes"
    // Esto hace que todos los usuarios con la app abierta o en background reciban la alerta
    _startFirestoreListener();

    // 5. Listener para mensajes FCM directos (desde consola o funciones)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showLocalNotification(
        title: message.notification?.title,
        body: message.notification?.body,
        data: message.data,
      );
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleMessageNavigation(message.data);
    });
  }

  static void _startFirestoreListener() {
    _firestore
        .collection('events')
        .where('status', isEqualTo: 'Pendiente')
        .snapshots()
        .listen((snapshot) {
      for (var change in snapshot.docChanges) {
        // Detectamos cuando un evento entra en la lista de pendientes (por creación o actualización)
        if (change.type == DocumentChangeType.added || change.type == DocumentChangeType.modified) {
          final data = change.doc.data() as Map<String, dynamic>;
          final event = EventModel.fromMap(change.doc.id, data);

          // Evitar notificar eventos viejos al encender la app
          if (event.createdAt.isAfter(_startTime.subtract(const Duration(seconds: 2)))) {
            _showLocalNotification(
              title: '🚨 ALERTA: ${event.priority.toUpperCase()}',
              body: '${event.description} - ${event.location}',
              data: {'eventId': event.id},
            );
            
            AlertService.checkAndCreateAlert(event);
          }
        }
      }
    });
  }

  static void _showLocalNotification({String? title, String? body, Map<String, dynamic>? data}) async {
    int id = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    await _localNotifications.show(
      id,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'high_importance_channel',
          'Notificaciones de Seguridad',
          channelDescription: 'Alertas críticas de cámaras en tiempo real.',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          playSound: true,
          enableVibration: true,
          fullScreenIntent: true, // Esto ayuda a que el banner se muestre encima
        ),
      ),
      payload: data != null ? jsonEncode(data) : null,
    );
  }

  static void _handleMessageNavigation(Map<String, dynamic> data) async {
    final String? eventId = data['eventId'];
    if (eventId != null && navigatorKey != null) {
      final event = await AlertService.getRelatedEvent(eventId);
      if (event != null) {
        navigatorKey!.currentState?.push(
          MaterialPageRoute(builder: (_) => EventDetailScreen(event: event)),
        );
      }
    }
  }
}
