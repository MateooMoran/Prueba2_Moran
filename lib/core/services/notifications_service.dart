import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationsService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static Future<void> init() async {
    await Firebase.initializeApp();
    await _messaging.requestPermission();
  }

  static Future<void> registerDeviceToken({required String userId}) async {
    final token = await _messaging.getToken();
    if (token == null) return;

    final client = Supabase.instance.client;
    await client.from('devices').upsert({
      'user_id': userId,
      'token': token,
    });
  }
}
