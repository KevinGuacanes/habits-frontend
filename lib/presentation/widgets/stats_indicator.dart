import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../config/theme.dart';

/// Indicador circular de progreso adaptable a tema.
class StatsIndicator extends StatelessWidget {
  final double percentage;
  final int daysFulfilled;
  final bool isLoading;

  const StatsIndicator({super.key, required this.percentage, required this.daysFulfilled, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    final clamped = percentage.clamp(0.0, 100.0);
    final normalized = clamped / 100;

    Color progressColor;
    List<Color> gradient;
    if (clamped >= 75) { progressColor = AppTheme.success; gradient = AppTheme.successGradient; }
    else if (clamped >= 50) { progressColor = AppTheme.warning; gradient = AppTheme.accentGradient; }
    else { progressColor = AppTheme.error; gradient = AppTheme.deleteGradient; }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.cardBg(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border(context)),
      ),
      child: Column(children: [
        Text('Progreso de Cumplimiento', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textPrimary(context))),
        const SizedBox(height: 24),
        isLoading
            ? const SizedBox(height: 150, child: Center(child: CircularProgressIndicator(color: AppTheme.primary)))
            : CircularPercentIndicator(
                radius: 72, lineWidth: 10, percent: normalized,
                center: Column(mainAxisSize: MainAxisSize.min, children: [
                  ShaderMask(
                    shaderCallback: (b) => LinearGradient(colors: gradient).createShader(b),
                    child: Text('${clamped.toStringAsFixed(1)}%', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                  Text('$daysFulfilled días', style: TextStyle(fontSize: 13, color: AppTheme.textSec(context))),
                ]),
                progressColor: progressColor,
                backgroundColor: AppTheme.border(context),
                circularStrokeCap: CircularStrokeCap.round,
                animation: true, animationDuration: 800,
              ),
        const SizedBox(height: 12),
      ]),
    );
  }
}
