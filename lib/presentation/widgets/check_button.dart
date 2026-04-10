import 'package:flutter/material.dart';
import '../../config/theme.dart';

/// Botón animado para marcar cumplimiento de un hábito.
class CheckButton extends StatefulWidget {
  final bool isChecked;
  final bool isLoading;
  final VoidCallback onPressed;

  const CheckButton({
    super.key,
    required this.isChecked,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  State<CheckButton> createState() => _CheckButtonState();
}

class _CheckButtonState extends State<CheckButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.isChecked || widget.isLoading) return;
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        _handleTap();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            gradient: widget.isChecked
                ? LinearGradient(colors: [
                    AppTheme.success.withAlpha(40),
                    AppTheme.success.withAlpha(15),
                  ])
                : const LinearGradient(colors: AppTheme.primaryGradient),
            borderRadius: BorderRadius.circular(16),
            border: widget.isChecked
                ? Border.all(color: AppTheme.success.withAlpha(80))
                : null,
            boxShadow: widget.isChecked
                ? null
                : [
                    BoxShadow(
                      color: AppTheme.primary.withAlpha(50),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: widget.isLoading
              ? const Center(
                  child: SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: Colors.white),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      widget.isChecked
                          ? Icons.check_circle_rounded
                          : Icons.check_rounded,
                      color: widget.isChecked
                          ? AppTheme.success
                          : Colors.white,
                      size: 24,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      widget.isChecked
                          ? '¡Cumplido hoy!'
                          : 'Marcar como cumplido',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: widget.isChecked
                            ? AppTheme.success
                            : Colors.white,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
