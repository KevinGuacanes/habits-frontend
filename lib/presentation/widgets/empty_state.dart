import 'package:flutter/material.dart';
import '../../config/theme.dart';

/// Widget de estado vacío adaptable a tema.
class EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const EmptyState({
    super.key,
    this.title = 'Sin resultados',
    this.subtitle = 'No hay hábitos que coincidan con los filtros.\nCrea uno nuevo o ajusta los filtros.',
    this.icon = Icons.search_off_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [AppTheme.primary.withAlpha(30), AppTheme.accent.withAlpha(15)]),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Icon(icon, size: 38, color: AppTheme.primary),
            ),
            const SizedBox(height: 22),
            Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppTheme.textPrimary(context))),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: AppTheme.textSec(context), height: 1.5)),
          ],
        ),
      ),
    );
  }
}
