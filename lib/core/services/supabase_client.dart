import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env_keys.dart';

class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> init() async {
    final url = dotenv.env[EnvKeys.supabaseUrl];
    final anonKey = dotenv.env[EnvKeys.supabaseAnonKey];

    if (url == null || anonKey == null) {
      debugPrint('❌ Configuración de Supabase incompleta. Revisa el archivo .env');
      return;
    }

    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );
  }
}
