import 'package:flutter/material.dart';
import 'package:flutter5_hm1/core/di/service_locator.dart';
import 'package:flutter5_hm1/feature/auth/data/domain/ui/bloc/auth_bloc.dart';
import 'package:flutter5_hm1/feature/auth/data/domain/ui/bloc/auth_event.dart';
import 'package:flutter5_hm1/feature/auth/data/domain/ui/bloc/auth_state.dart';
import 'package:flutter5_hm1/navigation/main_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final AuthBloc _authBloc = getIt<AuthBloc>();
  final TextEditingController _loginController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isPasswordHidden = true;
  String? _localError;

  @override
  void dispose() {
    _authBloc.close();
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLoginTap() {
    FocusScope.of(context).unfocus();
    final String login = _loginController.text.trim();
    final String password = _passwordController.text;
    if (login.isEmpty || password.isEmpty) {
      setState(() {
        _localError = 'Введите логин и пароль';
      });
      return;
    }
    setState(() {
      _localError = null;
    });
    _authBloc.add(LoginEvent(login: login, password: password));
  }

  void _openMain() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainPage()),
      (route) => false,
    );
  }

  InputDecoration _fieldDecoration(String hint, {Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      suffixIcon: suffixIcon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: BlocConsumer<AuthBloc, AuthState>(
              bloc: _authBloc,
              listener: (context, state) {
                if (state is AuthSuccess) {
                  _openMain();
                }
              },
              builder: (context, state) {
                final bool isLoading = state is AuthLoading;
                final String? error =
                    _localError ?? (state is AuthFailure ? state.message : null);

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Вход',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Войдите, чтобы читать новости',
                      style: TextStyle(fontSize: 16, color: Colors.black54),
                    ),
                    const SizedBox(height: 32),
                    TextField(
                      controller: _loginController,
                      enabled: !isLoading,
                      textInputAction: TextInputAction.next,
                      decoration: _fieldDecoration('Логин'),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _passwordController,
                      enabled: !isLoading,
                      obscureText: _isPasswordHidden,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) {
                        if (!isLoading) {
                          _onLoginTap();
                        }
                      },
                      decoration: _fieldDecoration(
                        'Пароль',
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordHidden
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              _isPasswordHidden = !_isPasswordHidden;
                            });
                          },
                        ),
                      ),
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        error,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14, color: Colors.red),
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _onLoginTap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('Войти'),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
