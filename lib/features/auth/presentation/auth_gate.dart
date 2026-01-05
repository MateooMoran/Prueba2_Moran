import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/app_user.dart';
import 'cubits/auth_cubit.dart';
import 'screens/sign_in_screen.dart';
import 'screens/home_placeholder_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit()..init(),
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          if (state is AuthLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (state is Authenticated) {
            return HomePlaceholderScreen(user: state.user);
          }
          return const SignInScreen();
        },
      ),
    );
  }
}
