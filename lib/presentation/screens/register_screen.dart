import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../config/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';

/// Pantalla de registro con animaciones y validación.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _fnCtrl = TextEditingController();
  final _lnCtrl = TextEditingController();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  DateTime _birthDate = DateTime(2000, 1, 1);
  int _gender = 1;
  bool _obs1 = true, _obs2 = true;

  late AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _fnCtrl.dispose();
    _lnCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_passCtrl.text != _confirmCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Las contraseñas no coinciden'), backgroundColor: AppTheme.error),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final msg = await auth.register(
      firstName: _fnCtrl.text.trim(),
      lastName: _lnCtrl.text.trim(),
      birthDate: _birthDate,
      gender: _gender,
      username: _userCtrl.text.trim(),
      password: _passCtrl.text,
    );

    if (!mounted) return;
    if (msg != null) {
      messenger.showSnackBar(SnackBar(content: Text('$msg — Inicia sesión'), backgroundColor: AppTheme.success));
      nav.pop();
    } else {
      messenger.showSnackBar(SnackBar(content: Text(auth.errorMessage), backgroundColor: AppTheme.error));
    }
  }

  Widget _a(int i, Widget child) {
    final s = (i * 0.08).clamp(0.0, 0.7);
    final e = (s + 0.3).clamp(0.0, 1.0);
    return FadeTransition(
      opacity: Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _animCtrl, curve: Interval(s, e, curve: Curves.easeOut)),
      ),
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(parent: _animCtrl, curve: Interval(s, e, curve: Curves.easeOut)),
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Cuenta'),
        actions: [
          IconButton(
            icon: Icon(theme.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            color: theme.isDark ? AppTheme.warning : AppTheme.primaryLight,
            onPressed: () => theme.toggle(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _a(0, Center(child: Column(children: [
                Container(
                  width: 68, height: 68,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: AppTheme.primaryGradient),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.checklist_rounded, color: Colors.white, size: 32),
                ),
                const SizedBox(height: 10),
                Text('Completa tus datos', style: TextStyle(color: AppTheme.textSec(context), fontSize: 13)),
              ]))),
              const SizedBox(height: 24),

              _a(1, Row(children: [
                Expanded(child: TextFormField(controller: _fnCtrl,
                    decoration: InputDecoration(label: const Text.rich(TextSpan(children: [TextSpan(text: 'Nombre'), TextSpan(text: ' *', style: TextStyle(color: AppTheme.error))])), hintText: 'Nombre', prefixIcon: const Icon(Icons.person_outline_rounded, color: AppTheme.primary, size: 20)),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null)),
                const SizedBox(width: 12),
                Expanded(child: TextFormField(controller: _lnCtrl,
                    decoration: InputDecoration(label: const Text.rich(TextSpan(children: [TextSpan(text: 'Apellido'), TextSpan(text: ' *', style: TextStyle(color: AppTheme.error))])), hintText: 'Apellido', prefixIcon: const Icon(Icons.person_outline_rounded, color: AppTheme.primary, size: 20)),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null)),
              ])),
              const SizedBox(height: 16),

              _a(2, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text.rich(TextSpan(children: [TextSpan(text: 'Fecha de nacimiento'), TextSpan(text: ' *', style: TextStyle(color: AppTheme.error))]), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final maxDate = DateTime.now().subtract(const Duration(days: 365 * 5));
                    final d = await showDatePicker(
                      context: context, 
                      initialDate: _birthDate.isBefore(maxDate) ? _birthDate : maxDate, 
                      firstDate: DateTime(1940), 
                      lastDate: maxDate
                    );
                    if (d != null) setState(() => _birthDate = d);
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: double.infinity, padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppTheme.cardBg(context), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.border(context))),
                    child: Row(children: [
                      const Icon(Icons.cake_rounded, color: AppTheme.primary, size: 20),
                      const SizedBox(width: 12),
                      Text(DateFormat('dd/MM/yyyy').format(_birthDate), style: TextStyle(fontSize: 15, color: AppTheme.textPrimary(context))),
                      const Spacer(),
                      Icon(Icons.chevron_right_rounded, color: AppTheme.textMut(context)),
                    ]),
                  ),
                ),
              ])),
              const SizedBox(height: 16),

              _a(3, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text.rich(TextSpan(children: [TextSpan(text: 'Género'), TextSpan(text: ' *', style: TextStyle(color: AppTheme.error))]), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Row(children: [
                  _GenderChip(label: 'Masculino', icon: Icons.male_rounded, selected: _gender == 1, 
                    activeGradient: AppTheme.primaryGradient, onTap: () => setState(() => _gender = 1)),
                  const SizedBox(width: 8),
                  _GenderChip(label: 'Femenino', icon: Icons.female_rounded, selected: _gender == 2, 
                    activeGradient: const [Colors.pinkAccent, Colors.pink], onTap: () => setState(() => _gender = 2)),
                  const SizedBox(width: 8),
                  _GenderChip(label: 'Otro', icon: Icons.transgender_rounded, selected: _gender == 3, 
                    activeGradient: AppTheme.goldGradient, onTap: () => setState(() => _gender = 3)),
                ]),
              ])),
              const SizedBox(height: 16),

              _a(4, TextFormField(controller: _userCtrl,
                  decoration: InputDecoration(label: const Text.rich(TextSpan(children: [TextSpan(text: 'Nombre de usuario'), TextSpan(text: ' *', style: TextStyle(color: AppTheme.error))])), hintText: 'Nombre de usuario', prefixIcon: const Icon(Icons.alternate_email, color: AppTheme.primary, size: 20)),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null)),
              const SizedBox(height: 16),

              _a(5, TextFormField(controller: _passCtrl, obscureText: _obs1,
                  decoration: InputDecoration(label: const Text.rich(TextSpan(children: [TextSpan(text: 'Contraseña'), TextSpan(text: ' *', style: TextStyle(color: AppTheme.error))])), hintText: 'Contraseña', prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppTheme.primary, size: 20),
                      suffixIcon: IconButton(icon: Icon(_obs1 ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: AppTheme.textMut(context), size: 20), onPressed: () => setState(() => _obs1 = !_obs1))),
                  validator: (v) { 
                    if (v == null || v.isEmpty) return 'Requerido'; 
                    if (v.length < 8) return 'Mín. 8 caracteres'; 
                    if (!RegExp(r'[A-Z]').hasMatch(v)) return 'Incluye 1 mayúscula';
                    if (!RegExp(r'[a-z]').hasMatch(v)) return 'Incluye 1 minúscula';
                    if (!RegExp(r'[0-9]').hasMatch(v)) return 'Incluye 1 número';
                    if (!RegExp(r'[\W_]').hasMatch(v)) return 'Incluye 1 especial';
                    return null; 
                  })),
              const SizedBox(height: 16),

              _a(6, TextFormField(controller: _confirmCtrl, obscureText: _obs2,
                  decoration: InputDecoration(label: const Text.rich(TextSpan(children: [TextSpan(text: 'Confirmar contraseña'), TextSpan(text: ' *', style: TextStyle(color: AppTheme.error))])), hintText: 'Confirmar contraseña', prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppTheme.primary, size: 20),
                      suffixIcon: IconButton(icon: Icon(_obs2 ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: AppTheme.textMut(context), size: 20), onPressed: () => setState(() => _obs2 = !_obs2))),
                  validator: (v) => v == null || v.isEmpty ? 'Confirma tu contraseña' : null)),
              const SizedBox(height: 28),

              _a(7, Consumer<AuthProvider>(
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
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                      child: auth.isLoading
                          ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                          : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.how_to_reg_rounded, size: 20), SizedBox(width: 8), Text('Crear Cuenta', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))]),
                    ),
                  ),
                ),
              )),
              const SizedBox(height: 20),

              _a(7, Center(child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('¿Ya tienes cuenta? ', style: TextStyle(color: AppTheme.textSec(context), fontSize: 14)),
                  GestureDetector(onTap: () => Navigator.pop(context),
                      child: const Text('Inicia sesión', style: TextStyle(color: AppTheme.primary, fontSize: 14, fontWeight: FontWeight.w600))),
                ],
              ))),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _GenderChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final List<Color> activeGradient;
  final VoidCallback onTap;
  const _GenderChip({required this.label, required this.icon, required this.selected, required this.activeGradient, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            gradient: selected ? LinearGradient(colors: activeGradient) : null,
            color: selected ? null : AppTheme.cardBg(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? Colors.transparent : AppTheme.border(context)),
          ),
          child: Column(children: [
            Icon(icon, color: selected ? Colors.white : AppTheme.textMut(context), size: 22),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                color: selected ? Colors.white : AppTheme.textSec(context))),
          ]),
        ),
      ),
    );
  }
}
