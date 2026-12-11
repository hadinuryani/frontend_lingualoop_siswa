import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_input.dart';

/// Fitur 1: Halaman Login Siswa terhubung ke `POST /api/v1/auth/login`.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  String? _identifierError;
  String? _passwordError;
  String? _serverError;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final String identifier = _identifierController.text.trim();
    final String password = _passwordController.text;

    setState(() {
      _identifierError =
          identifier.isEmpty ? 'Username atau email wajib diisi.' : null;
      _passwordError =
          password.isEmpty ? 'Kata sandi wajib diisi.' : null;
      _serverError = null;
    });

    if (_identifierError != null || _passwordError != null) return;

    setState(() => _isLoading = true);

    try {
      await _authService.login(
        identifier: identifier,
        password: password,
      );
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.main,
        (Route<dynamic> _) => false,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _serverError = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _serverError = 'Gagal melakukan login. Silakan coba lagi.';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color canvasColor = isDark ? AppColors.darkBg : Colors.white;
    final Color titleColor =
        isDark ? AppColors.darkText : AppColors.lightText;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        SystemNavigator.pop();
      },
      child: Scaffold(
      backgroundColor: canvasColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Logo resmi LinguaLoop di atas form
                  Center(
                    child: Container(
                      padding: isDark
                          ? const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            )
                          : EdgeInsets.zero,
                      decoration: isDark
                          ? BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            )
                          : null,
                      child: ClipRect(
                        child: Align(
                          alignment: Alignment.center,
                          heightFactor: 0.62,
                          child: Image.asset(
                            'assets/images/lingualoop_logo.png',
                            width: 180,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Text(
                    'Masuk ke Akun Siswa',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  if (_serverError != null) ...<Widget>[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.danger.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Icon(
                            Icons.error_outline_rounded,
                            size: 18,
                            color: AppColors.danger,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _serverError!,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.danger,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  AppInput(
                    label: 'Username atau Email',
                    hint: 'Contoh: student atau student@lingualoop.com',
                    requiredField: true,
                    prefixIcon: Icons.person_outline_rounded,
                    controller: _identifierController,
                    keyboardType: TextInputType.emailAddress,
                    errorText: _identifierError,
                    onChanged: (_) {
                      if (_identifierError != null || _serverError != null) {
                        setState(() {
                          _identifierError = null;
                          _serverError = null;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  AppInput(
                    label: 'Kata Sandi',
                    hint: 'Masukkan kata sandi',
                    requiredField: true,
                    isPassword: true,
                    prefixIcon: Icons.lock_outline_rounded,
                    controller: _passwordController,
                    errorText: _passwordError,
                    onChanged: (_) {
                      if (_passwordError != null || _serverError != null) {
                        setState(() {
                          _passwordError = null;
                          _serverError = null;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 22),
                  AppButton(
                    label: 'Masuk',
                    icon: Icons.login_rounded,
                    isLoading: _isLoading,
                    onPressed: _handleLogin,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
    );
  }
}
