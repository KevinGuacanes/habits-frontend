import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';

/// Pantalla de inicio de sesión con animaciones.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  late AnimationController _animCtrl;
  late List<Animation<double>> _fades;
  late List<Animation<Offset>> _slides;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200),
    );

    _fades = List.generate(5, (i) {
      final s = i * 0.12;
      final e = (s + 0.4).clamp(0.0, 1.0);
      return Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _animCtrl, curve: Interval(s, e, curve: Curves.easeOut)),
      );
    });
    _slides = List.generate(5, (i) {
      final s = i * 0.12;
      final e = (s + 0.4).clamp(0.0, 1.0);
      return Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(
        CurvedAnimation(parent: _animCtrl, curve: Interval(s, e, curve: Curves.easeOut)),
      );
    });

    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.login(
      username: _usernameCtrl.text.trim(),
      password: _passwordCtrl.text,
    );

    if (!mounted) return;
    if (success) {
      Navigator.pushReplacementNamed(context, '/');
    } else {
      // Extraer mensaje limpio del error
      String msg = auth.errorMessage;
      // ServerException: message (status: 401)
      final match = RegExp(r'ServerException: (.+?) \(status:').firstMatch(msg);
      if (match != null) {
        msg = match.group(1)!;
      }

      // Detectar si es bloqueo de admin
      final isBlocked = msg.contains('deshabilitada');

      if (mounted) {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            icon: Icon(
              isBlocked ? Icons.block_rounded : Icons.error_outline_rounded,
              color: AppTheme.error,
              size: 48,
            ),
            title: Text(
              isBlocked ? 'Cuenta Bloqueada' : 'Error de Acceso',
              style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.textPrimary(context)),
            ),
            content: Text(
              isBlocked
                  ? 'Tu cuenta ha sido bloqueada por el administrador. Contacta al administrador para más información.'
                  : msg,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSec(context), fontSize: 14),
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isBlocked ? AppTheme.error : AppTheme.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Entendido', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        );
      }
    }
  }

  Widget _a(int i, Widget child) => FadeTransition(
        opacity: _fades[i],
        child: SlideTransition(position: _slides[i], child: child),
      );

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(theme.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            color: theme.isDark ? AppTheme.warning : AppTheme.primaryLight,
            onPressed: () => theme.toggle(),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _a(0, Container(
                    width: 88, height: 88,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: AppTheme.primaryGradient),
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(color: AppTheme.primary.withAlpha(60), blurRadius: 28, offset: const Offset(0, 8)),
                      ],
                    ),
                    child: const Icon(Icons.checklist_rounded, color: Colors.white, size: 44),
                  )),
                  const SizedBox(height: 28),
                  _a(1, Column(children: [
                    Text('Bienvenido',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppTheme.textPrimary(context))),
                    const SizedBox(height: 6),
                    Text('Inicia sesión para gestionar tus hábitos',
                        style: TextStyle(color: AppTheme.textSec(context), fontSize: 14)),
                  ])),
                  const SizedBox(height: 36),
                  _a(2, TextFormField(
                    controller: _usernameCtrl,
                    decoration: InputDecoration(
                      hintText: 'Usuario',
                      prefixIcon: const Icon(Icons.person_outline_rounded, color: AppTheme.primary),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Ingresa tu usuario' : null,
                  )),
                  const SizedBox(height: 16),
                  _a(3, TextFormField(
                    controller: _passwordCtrl,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      hintText: 'Contraseña',
                      prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppTheme.primary),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                          color: AppTheme.textMut(context), size: 20,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) => v == null || v.isEmpty ? 'Ingresa tu contraseña' : null,
                  )),
                  const SizedBox(height: 28),
                  _a(4, Consumer<AuthProvider>(
                    builder: (_, auth, _) => SizedBox(
                      width: double.infinity, height: 54,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: AppTheme.primaryGradient),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [BoxShadow(color: AppTheme.primary.withAlpha(50), blurRadius: 16, offset: const Offset(0, 6))],
                        ),
                        child: ElevatedButton(
                          onPressed: auth.isLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: auth.isLoading
                              ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                              : const Text('Iniciar Sesión', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ),
                  )),
                  const SizedBox(height: 24),
                  _a(4, Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('¿No tienes cuenta? ', style: TextStyle(color: AppTheme.textSec(context), fontSize: 14)),
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, '/register'),
                        child: const Text('Regístrate',
                            style: TextStyle(color: AppTheme.primary, fontSize: 14, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  )),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
