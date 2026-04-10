import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../config/theme.dart';
import '../providers/habit_provider.dart';

/// Pantalla de creación adaptable a tema.
class CreateHabitScreen extends StatefulWidget {
  const CreateHabitScreen({super.key});

  @override
  State<CreateHabitScreen> createState() => _CreateHabitScreenState();
}

class _CreateHabitScreenState extends State<CreateHabitScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _freq = 'Diario';
  DateTime _start = DateTime.now();
  bool _loading = false;

  late AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _animCtrl.forward();
  }

  @override
  void dispose() { _animCtrl.dispose(); _nameCtrl.dispose(); _descCtrl.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final p = context.read<HabitProvider>();
    final ok = await p.addHabit(name: _nameCtrl.text.trim(), description: _descCtrl.text.trim(), frequency: _freq, startDate: _start);
    if (!mounted) return;
    setState(() => _loading = false);
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('¡Hábito creado! 🎉'), backgroundColor: AppTheme.success));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${p.errorMessage}'), backgroundColor: AppTheme.error));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo Hábito')),
      body: FadeTransition(
        opacity: Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 72, height: 72,
                decoration: BoxDecoration(gradient: const LinearGradient(colors: AppTheme.primaryGradient), borderRadius: BorderRadius.circular(20)),
                child: const Icon(Icons.add_task_rounded, size: 36, color: Colors.white))),
            const SizedBox(height: 8),
            Center(child: Text('Define tu nuevo hábito', style: TextStyle(color: AppTheme.textSec(context), fontSize: 13))),
            const SizedBox(height: 28),

            Text('Nombre', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppTheme.textPrimary(context))),
            const SizedBox(height: 8),
            TextFormField(controller: _nameCtrl,
                decoration: const InputDecoration(hintText: 'Ej: Hacer ejercicio', prefixIcon: Icon(Icons.edit_rounded, color: AppTheme.primary)),
                validator: (v) => v == null || v.trim().isEmpty ? 'Requerido' : null),
            const SizedBox(height: 22),

            Text('Descripción', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppTheme.textPrimary(context))),
            const SizedBox(height: 8),
            TextFormField(controller: _descCtrl, maxLines: 3, decoration: const InputDecoration(hintText: 'Opcional')),
            const SizedBox(height: 22),

            Text('Frecuencia', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppTheme.textPrimary(context))),
            const SizedBox(height: 10),
            Row(children: [
              _FQ(label: 'Diario', icon: Icons.today_rounded, sel: _freq == 'Diario', grad: AppTheme.dailyGradient, onTap: () => setState(() => _freq = 'Diario')),
              const SizedBox(width: 12),
              _FQ(label: 'Semanal', icon: Icons.date_range_rounded, sel: _freq == 'Semanal', grad: AppTheme.weeklyGradient, onTap: () => setState(() => _freq = 'Semanal')),
            ]),
            const SizedBox(height: 22),

            Text('Fecha de inicio', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppTheme.textPrimary(context))),
            const SizedBox(height: 8),
            InkWell(
              onTap: () async {
                final d = await showDatePicker(context: context, initialDate: _start, firstDate: DateTime(2020), lastDate: DateTime.now());
                if (d != null) setState(() => _start = d);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppTheme.cardBgE(context), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.border(context))),
                  child: Row(children: [
                    const Icon(Icons.calendar_today_rounded, color: AppTheme.primary, size: 20),
                    const SizedBox(width: 12),
                    Text(DateFormat('dd/MM/yyyy').format(_start), style: TextStyle(fontSize: 15, color: AppTheme.textPrimary(context))),
                    const Spacer(),
                    Icon(Icons.chevron_right_rounded, color: AppTheme.textMut(context)),
                  ])),
            ),
            const SizedBox(height: 36),

            SizedBox(width: double.infinity, height: 52, child: Container(
              decoration: BoxDecoration(gradient: const LinearGradient(colors: AppTheme.primaryGradient), borderRadius: BorderRadius.circular(14),
                  boxShadow: [BoxShadow(color: AppTheme.primary.withAlpha(50), blurRadius: 16, offset: const Offset(0, 6))]),
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                child: _loading
                    ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                    : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.check_rounded, size: 20), SizedBox(width: 8), Text('Crear Hábito')]),
              ),
            )),
          ])),
        ),
      ),
    );
  }
}

class _FQ extends StatelessWidget {
  final String label; final IconData icon; final bool sel; final List<Color> grad; final VoidCallback onTap;
  const _FQ({required this.label, required this.icon, required this.sel, required this.grad, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(child: GestureDetector(onTap: onTap, child: AnimatedContainer(
      duration: const Duration(milliseconds: 200), padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(gradient: sel ? LinearGradient(colors: grad) : null, color: sel ? null : AppTheme.cardBgE(context),
          borderRadius: BorderRadius.circular(14), border: Border.all(color: sel ? Colors.transparent : AppTheme.border(context))),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: sel ? Colors.white : AppTheme.textMut(context), size: 20),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(color: sel ? Colors.white : AppTheme.textSec(context), fontWeight: sel ? FontWeight.w600 : FontWeight.normal, fontSize: 15)),
      ]),
    )));
  }
}
