import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app/pet_adopt_app.dart';
import 'core/services/supabase_client.dart';
import 'core/services/notifications_service.dart';
import 'features/auth/presentation/cubits/auth_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    debugPrint('❌ Error cargando .env: $e');
  }

  try {
    await SupabaseService.init();
  } catch (e) {
    debugPrint('❌ Error inicializando Supabase: $e');
  }

  try {
    await NotificationsService.init();
  } catch (e) {
    debugPrint('❌ Error inicializando notificaciones: $e');
  }

  runApp(
    BlocProvider(
      create: (_) => AuthCubit()..init(),
      child: const PetAdoptApp(),
    ),
  );
}
