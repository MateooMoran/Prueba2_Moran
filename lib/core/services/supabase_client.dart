import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env_keys.dart';

class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> init() async {
    await Supabase.initialize(
      url: dotenv.env[EnvKeys.supabaseUrl]!,
      anonKey: dotenv.env[EnvKeys.supabaseAnonKey]!,
    );
  }
}
