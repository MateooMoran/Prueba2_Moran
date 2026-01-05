import 'package:flutter/material.dart';

import '../features/auth/presentation/auth_gate.dart';

class AppRouter {
  const AppRouter._();

  static Widget get initialRoute => const AuthGate();
}
