import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../cubits/auth_cubit.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  String _role = 'adopter';
  bool _isRegisterMode = false;
  bool _passwordVisible = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text.trim();

    if (_isRegisterMode) {
      final name = _nameCtrl.text.trim();
      context.read<AuthCubit>().signUpWithEmail(
            email: email,
            password: password,
            name: name,
            role: _role,
          );
    } else {
      context.read<AuthCubit>().signInWithEmail(
            email: email,
            password: password,
          );
    }
  }

  void _showResetPasswordDialog(BuildContext context) {
    final emailController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restablecer contraseña'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Ingresa tu correo electrónico y te enviaremos un enlace para restablecer tu contraseña.'),
            const SizedBox(height: 16),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Correo electrónico',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final email = emailController.text.trim();
              if (email.isNotEmpty) {
                Navigator.pop(context);
                context.read<AuthCubit>().resetPassword(email);
              }
            },
            child: const Text('Enviar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is Unauthenticated && state.message != null) {
          final isSuccess = state.message!.startsWith('Registro exitoso');
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(
                    isSuccess ? Icons.check_circle_outline : Icons.error_outline,
                    color: Colors.white,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      state.message!,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              backgroundColor: isSuccess
                  ? const Color(0xFF4CAF50) // Verde más brillante para éxito
                  : const Color(0xFFE74C3C),
              margin: const EdgeInsets.all(16),
              duration: const Duration(seconds: 6), // Más tiempo para leer
              action: isSuccess 
                  ? SnackBarAction(
                      label: 'OK',
                      textColor: Colors.white,
                      onPressed: () {},
                    )
                  : null,
            ),
          );
          
          if (isSuccess) {
            // Pequeño delay para asegurar que el SnackBar se vea antes del cambio
            Future.delayed(const Duration(milliseconds: 300), () {
              if (mounted) {
                setState(() {
                  _isRegisterMode = false;
                  _passwordCtrl.clear();
                });
              }
            });
          }
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFFBF8),
                  Color(0xFFFFE8F0),
                ],
              ),
            ),
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24.0, vertical: 20.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (state is Unauthenticated && state.message != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFE8E6),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE74C3C)),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.info_outline,
                                    color: Color(0xFFE74C3C)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    state.message!,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    const Color(0xFFFF6B9D).withOpacity(0.15),
                                blurRadius: 40,
                                offset: const Offset(0, 15),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // Header icon
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFFF6B9D),
                                      Color(0xFFFFB6C1)
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFFF6B9D)
                                          .withOpacity(0.4),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.pets,
                                  size: 52,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'PetAdopt',
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: const Color(0xFFFF6B9D),
                                  fontSize: 32,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Dale un hogar a quien más lo necesita 🐾',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize: 15,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 28),

                              // Toggle buttons
                              Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F5F5),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                padding: const EdgeInsets.all(4),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: isLoading
                                            ? null
                                            : () => setState(
                                                () => _isRegisterMode = false),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 14),
                                          decoration: BoxDecoration(
                                            color: !_isRegisterMode
                                                ? Colors.white
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            boxShadow: !_isRegisterMode
                                                ? [
                                                    BoxShadow(
                                                      color: Colors.black
                                                          .withOpacity(0.05),
                                                      blurRadius: 8,
                                                      offset:
                                                          const Offset(0, 2),
                                                    ),
                                                  ]
                                                : null,
                                          ),
                                          child: Text(
                                            'Iniciar sesión',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontWeight: !_isRegisterMode
                                                  ? FontWeight.w600
                                                  : FontWeight.w500,
                                              color: !_isRegisterMode
                                                  ? const Color(0xFFFF6B9D)
                                                  : const Color(0xFF74849A),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: isLoading
                                            ? null
                                            : () => setState(
                                                () => _isRegisterMode = true),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 14),
                                          decoration: BoxDecoration(
                                            color: _isRegisterMode
                                                ? Colors.white
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            boxShadow: _isRegisterMode
                                                ? [
                                                    BoxShadow(
                                                      color: Colors.black
                                                          .withOpacity(0.05),
                                                      blurRadius: 8,
                                                      offset:
                                                          const Offset(0, 2),
                                                    ),
                                                  ]
                                                : null,
                                          ),
                                          child: Text(
                                            'Registrarse',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontWeight: _isRegisterMode
                                                  ? FontWeight.w600
                                                  : FontWeight.w500,
                                              color: _isRegisterMode
                                                  ? const Color(0xFFFF6B9D)
                                                  : const Color(0xFF74849A),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),

                              // Email field
                              TextFormField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                enabled: !isLoading,
                                validator: (v) {
                                  if (v == null || v.isEmpty) {
                                    return 'Ingresa un correo electrónico';
                                  }
                                  if (!v.contains('@') || !v.contains('.')) {
                                    return 'Formato de correo inválido';
                                  }
                                  final lower = v.toLowerCase().trim();
                                  if (lower.endsWith('.con')) {
                                    return 'Revisa el dominio, parece que quisiste escribir ".com" u otro (.com, .net, .org, etc.).';
                                  }
                                  return null;
                                },
                                decoration: const InputDecoration(
                                  labelText: 'Correo electrónico',
                                  prefixIcon: Icon(Icons.email_outlined,
                                      color: Color(0xFF74849A)),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Password field
                              TextFormField(
                                controller: _passwordCtrl,
                                obscureText: !_passwordVisible,
                                enabled: !isLoading,
                                validator: (v) => v == null || v.length < 6
                                    ? 'Mínimo 6 caracteres'
                                    : null,
                                decoration: InputDecoration(
                                  labelText: 'Contraseña',
                                  prefixIcon: const Icon(Icons.lock_outline,
                                      color: Color(0xFF74849A)),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _passwordVisible
                                          ? Icons.visibility_off
                                          : Icons.visibility,
                                      color: const Color(0xFF74849A),
                                    ),
                                    onPressed: () => setState(() =>
                                        _passwordVisible = !_passwordVisible),
                                  ),
                                ),
                              ),

                              if (_isRegisterMode) ...[
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _nameCtrl,
                                  enabled: !isLoading,
                                  validator: (v) => v == null || v.isEmpty
                                      ? 'Obligatorio'
                                      : null,
                                  decoration: const InputDecoration(
                                    labelText: 'Nombre completo',
                                    prefixIcon: Icon(Icons.person_outline,
                                        color: Color(0xFF74849A)),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                DropdownButtonFormField<String>(
                                  value: _role,
                                  decoration: const InputDecoration(
                                    labelText: 'Tipo de usuario',
                                    prefixIcon: Icon(Icons.badge_outlined,
                                        color: Color(0xFF74849A)),
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'adopter',
                                      child: Row(
                                        children: [
                                          Icon(Icons.favorite,
                                              color: Color(0xFFFF6B9D),
                                              size: 20),
                                          SizedBox(width: 12),
                                          Text('Adoptante'),
                                        ],
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'shelter',
                                      child: Row(
                                        children: [
                                          Icon(Icons.home_work,
                                              color: Color(0xFF4ECDC4),
                                              size: 20),
                                          SizedBox(width: 12),
                                          Text('Refugio'),
                                        ],
                                      ),
                                    ),
                                  ],
                                  onChanged: isLoading
                                      ? null
                                      : (v) => setState(() => _role = v!),
                                ),
                              ],

                              const SizedBox(height: 28),

                              // Submit button
                              ElevatedButton(
                                onPressed: isLoading ? null : _submit,
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(56),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: isLoading
                                    ? const SizedBox(
                                        height: 22,
                                        width: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            _isRegisterMode
                                                ? Icons.person_add_rounded
                                                : Icons.login_rounded,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(_isRegisterMode
                                              ? 'Registrarse'
                                              : 'Iniciar sesión'),
                                        ],
                                      ),
                              ),
                              const SizedBox(height: 20),

                              // Divider
                              Row(
                                children: [
                                  const Expanded(
                                      child: Divider(color: Color(0xFFE0E0E0))),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    child: Text(
                                      'o continúa con',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: const Color(0xFF74849A),
                                      ),
                                    ),
                                  ),
                                  const Expanded(
                                      child: Divider(color: Color(0xFFE0E0E0))),
                                ],
                              ),
                              const SizedBox(height: 20),

                              // Google button
                              OutlinedButton.icon(
                                onPressed: isLoading
                                    ? null
                                    : () => context
                                        .read<AuthCubit>()
                                        .signInWithGoogle(),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(54),
                                  side: const BorderSide(
                                      color: Color(0xFFE0E0E0), width: 1.5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                icon: const FaIcon(FontAwesomeIcons.google,
                                    size: 20, color: Color(0xFFDB4437)),
                                label: const Text(
                                  'Continuar con Google',
                                  style: TextStyle(
                                    color: Color(0xFF2D3436),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              
                              // Botón de olvidaste tu contraseña
                              if (!_isRegisterMode) ...[
                                const SizedBox(height: 16),
                                TextButton(
                                  onPressed: isLoading
                                      ? null
                                      : () => _showResetPasswordDialog(context),
                                  child: const Text(
                                    '¿Olvidaste tu contraseña?',
                                    style: TextStyle(
                                      color: Color(0xFF4ECDC4),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
