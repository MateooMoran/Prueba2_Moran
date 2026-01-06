import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:prueba2_petadopt/core/services/notifications_service.dart';

import 'cubits/auth_cubit.dart';
import 'screens/sign_in_screen.dart';
import 'screens/home_placeholder_screen.dart';
import 'screens/user_role_selection_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is Authenticated) {
          NotificationsService.registerDeviceToken(userId: state.user.id);
          // Iniciar escucha de notificaciones en tiempo real
          NotificationsService.listenToAdoptionRequests(
            state.user.id,
            state.user.role == 'shelter',
          );
        }
      },
      builder: (context, state) {
        if (state is AuthLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (state is Authenticated) {
          final user = state.user;
          // Solo pedimos selección de tipo de usuario si aún no tiene rol.
          // Una vez que el usuario elige 'adopter' o 'shelter', siempre
          // lo llevamos directamente al home, aunque su perfil esté incompleto.
          if (user.role == null) {
            return UserRoleSelectionScreen(user: user);
          }

          return HomePlaceholderScreen(user: user);
        }
        return const SignInScreen();
      },
    );
  }
}
