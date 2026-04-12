import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../config/theme.dart';
import '../../core/constants/api_constants.dart';
import '../../core/services/token_service.dart';

/// Pantalla de dashboard del usuario con sus métricas.
class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({super.key});

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _animCtrl;
  bool _isLoading = true;
  int _totalHabits = 0;
  int _activeHabits = 0;
  int _totalLogs = 0;
  int _logsToday = 0;
  String? _quote;
  
  late AnimationController _glowCtrl;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _glowAnimation = Tween<double>(begin: 4, end: 12).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut),
    );
    _glowCtrl.repeat(reverse: true);
    
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() => _isLoading = true);
    try {
      // Cargar datos del dashboard y frase positiva en paralelo
      await Future.wait([
        _loadStats(),
        _loadQuote(),
      ]);
    } catch (_) {
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        _animCtrl.reset();
        _animCtrl.forward();
      }
    }
  }

  Future<void> _loadStats() async {
    try {
      final url = '${ApiConstants.profileUrl}/dashboard';
      final res = await http.get(Uri.parse(url), headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${TokenService.token}'
      });

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          _totalHabits = data['totalHabits'] ?? 0;
          _activeHabits = data['activeHabits'] ?? 0;
          _totalLogs = data['totalLogs'] ?? 0;
          _logsToday = data['logsToday'] ?? 0;
        });
      }
    } catch (_) {}
  }

  Future<void> _loadQuote() async {
    try {
      final res = await http.get(Uri.parse(ApiConstants.positiveQuoteUrl));
      if (res.statusCode == 200) {
        final data = jsonDecode(utf8.decode(res.bodyBytes));
        setState(() => _quote = data['text']);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  Widget _anim(int i, Widget child) {
    final s = (i * 0.1).clamp(0.0, 0.6);
    final e = (s + 0.4).clamp(0.0, 1.0);
    return FadeTransition(
      opacity: Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _animCtrl, curve: Interval(s, e, curve: Curves.easeOut)),
      ),
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
          CurvedAnimation(parent: _animCtrl, curve: Interval(s, e, curve: Curves.easeOut)),
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadDashboard,
                color: AppTheme.primary,
                child: ListView(
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 600),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHeader(context),
                              const SizedBox(height: 12),
                              _anim(0, _buildQuoteSection()),
                              const SizedBox(height: 20),
                              _anim(1, _buildSummaryCards()),
                              const SizedBox(height: 24),
                              _anim(2, _buildLogsSection()),
                              const SizedBox(height: 80),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildQuoteSection() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 800),
      child: _quote != null
          ? AnimatedBuilder(
              key: ValueKey(_quote),
              animation: _glowAnimation,
              builder: (context, child) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.format_quote_rounded, color: AppTheme.primary.withAlpha(50), size: 24),
                      const SizedBox(height: 4),
                      Text(
                        _quote!,
                        style: TextStyle(
                          fontSize: 22,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w700, // Outfit bold look
                          color: AppTheme.textPrimary(context),
                          height: 1.25,
                          letterSpacing: -0.8,
                          shadows: [
                            Shadow(
                              color: AppTheme.primary.withAlpha(50),
                              blurRadius: _glowAnimation.value,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dashboard',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary(context),
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                'Métricas de tu progreso',
                style: TextStyle(color: AppTheme.textSec(context), fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCards() {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            icon: Icons.bolt_rounded,
            label: 'Hábitos Totales',
            value: '$_totalHabits',
            gradient: AppTheme.primaryGradient,
            sub: '$_activeHabits activos',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryCard(
            icon: Icons.check_circle_rounded,
            label: 'Cumplidos Hoy',
            value: '$_logsToday',
            gradient: AppTheme.successGradient,
            sub: 'Sigue la racha!',
          ),
        ),
      ],
    );
  }

  Widget _buildLogsSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBg(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.show_chart_rounded, color: AppTheme.accent, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                'Progreso Global',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text('$_totalLogs', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppTheme.textPrimary(context))),
                    const SizedBox(height: 4),
                    Text('Interacciones\ntotales', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textSec(context), fontSize: 13, height: 1.2)),
                  ],
                ),
              ),
              Container(width: 1, height: 60, color: AppTheme.border(context)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text('$_activeHabits', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppTheme.textPrimary(context))),
                    const SizedBox(height: 4),
                    Text('Hábitos en\nseguimiento', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textSec(context), fontSize: 13, height: 1.2)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final List<Color> gradient;
  final String sub;

  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.gradient,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border(context)),
        boxShadow: [
          BoxShadow(
            color: gradient[0].withAlpha(15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradient),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(height: 12),
          Text(label, style: TextStyle(color: AppTheme.textSec(context), fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.textPrimary(context)),
          ),
          const SizedBox(height: 4),
          Text(
            sub,
            style: TextStyle(fontSize: 11, color: AppTheme.textMut(context), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
