import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

class NotificationsService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  static bool _isInitialized = false;

  static Future<bool> requestPermissions() async {
    if (kIsWeb) return true;

    // Solicitar permisos de notificaciones
    final status = await Permission.notification.request();
    
    if (status.isGranted) {
      return true;
    } else if (status.isDenied) {
      print('⚠️ Permisos de notificaciones denegados');
      return false;
    } else if (status.isPermanentlyDenied) {
      print('⚠️ Permisos de notificaciones denegados permanentemente. Abre ajustes.');
      await openAppSettings();
      return false;
    }
    
    return false;
  }

  static Future<void> init() async {
    if (kIsWeb || _isInitialized) return;

    // Solicitar permisos primero
    final hasPermission = await requestPermissions();
    if (!hasPermission) {
      print('⚠️ No se tienen permisos de notificaciones');
      return;
    }

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    final initialized = await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        print('📱 Notificación tocada: ${details.payload ?? "sin payload"}');
        // Aquí podrías navegar a una pantalla específica según el payload
      },
    );

    if (initialized ?? false) {
      _isInitialized = true;
      print('✅ NotificationsService inicializado correctamente');
    } else {
      print('❌ Error al inicializar NotificationsService');
    }

    // Solicitar permisos en Android 13+
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    if (kIsWeb || !_isInitialized) {
      print('⚠️ NotificationsService no inicializado o en web');
      return;
    }

    const androidDetails = AndroidNotificationDetails(
      'petadopt_channel',
      'PetAdopt Notifications',
      channelDescription: 'Notificaciones de adopción y solicitudes',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
      enableVibration: true,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _notificationsPlugin.show(
        DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title,
        body,
        details,
        payload: payload,
      );
      print('✅ Notificación mostrada: $title');
    } catch (e) {
      print('❌ Error al mostrar notificación: $e');
    }
  }

  /// Cancela todas las notificaciones
  static Future<void> cancelAllNotifications() async {
    if (kIsWeb) return;
    await _notificationsPlugin.cancelAll();
    print('🗑️ Todas las notificaciones canceladas');
  }

  /// Verifica el estado actual de los permisos
  static Future<bool> checkPermissions() async {
    if (kIsWeb) return true;
    final status = await Permission.notification.status;
    return status.isGranted;
  }

  /// Registra el dispositivo para recibir notificaciones (placeholder)
  static Future<void> registerDeviceToken({required String userId}) async {
    // Con notificaciones locales no necesitamos registrar tokens
    // Esta función se mantiene para compatibilidad
    return;
  }

  /// Escucha cambios en tiempo real de solicitudes de adopción
  static void listenToAdoptionRequests(String userId, bool isShelter) {
    if (kIsWeb || !_isInitialized) return;

    final supabase = Supabase.instance.client;

    if (isShelter) {
      // Refugio: escucha nuevas solicitudes para sus mascotas
      print('👂 Escuchando solicitudes de adopción para refugio: $userId');
      supabase
          .from('adoption_requests')
          .stream(primaryKey: ['id'])
          .eq('shelter_id', userId)
          .listen((data) {
            if (data.isNotEmpty) {
              final lastRequest = data.last;
              if (lastRequest['status'] == 'pending') {
                showNotification(
                  title: '🐾 Nueva solicitud de adopción',
                  body: 'Tienes una nueva solicitud para una de tus mascotas',
                  payload: 'adoption_request_${lastRequest['id']}',
                );
              }
            }
          },
          onError: (error) {
            print('❌ Error escuchando solicitudes: $error');
          });
    } else {
      // Adoptante: escucha cambios de estado en sus solicitudes
      print('👂 Escuchando solicitudes de adopción para adoptante: $userId');
      supabase
          .from('adoption_requests')
          .stream(primaryKey: ['id'])
          .eq('adopter_id', userId)
          .listen((data) {
            if (data.isNotEmpty) {
              final lastRequest = data.last;
              final status = lastRequest['status'];
              
              if (status == 'approved') {
                showNotification(
                  title: '✅ Solicitud aprobada',
                  body: '¡Felicidades! Tu solicitud de adopción fue aprobada',
                  payload: 'adoption_request_${lastRequest['id']}',
                );
              } else if (status == 'rejected') {
                showNotification(
                  title: '❌ Solicitud rechazada',
                  body: 'Tu solicitud fue rechazada. Intenta con otra mascota',
                  payload: 'adoption_request_${lastRequest['id']}',
                );
              }
            }
          },
          onError: (error) {
            print('❌ Error escuchando solicitudes: $error');
          });
    }
  }

  /// Método de prueba para verificar que las notificaciones funcionan
  static Future<void> testNotification() async {
    await showNotification(
      title: '🧪 Notificación de prueba',
      body: 'Si ves esto, las notificaciones están funcionando correctamente',
      payload: 'test',
    );
  }
}
