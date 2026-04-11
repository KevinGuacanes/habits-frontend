import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:intl/intl.dart';

import '../../config/theme.dart';
import '../../core/services/token_service.dart';
import '../providers/habit_provider.dart';
import '../widgets/habit_card.dart';
import '../widgets/empty_state.dart';

/// Pantalla principal con filtros, animaciones y lista de hábitos.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _listAnimCtrl;
  int _animKey = 0;
  bool _showSearch = false;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _listAnimCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HabitProvider>().loadHabits();
    });
  }

  @override
  void dispose() {
    _listAnimCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _replay() {
    setState(() => _animKey++);
    _listAnimCtrl.reset();
    _listAnimCtrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            if (_showSearch) _buildSearchBar(),
            const SizedBox(height: 16),
            _buildFilters(),
            const SizedBox(height: 8),
            Expanded(
              child: Consumer<HabitProvider>(
                builder: (_, p, _) {
                  switch (p.state) {
                    case HabitState.loading:
                    case HabitState.initial:
                      return _shimmer(context);
                    case HabitState.error:
                      return _error(p);
                    case HabitState.loaded:
                      return p.habits.isEmpty ? const EmptyState() : _list(p);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hola, ${TokenService.displayName}',
                    style: TextStyle(fontSize: 14, color: AppTheme.textSec(context))),
                const SizedBox(height: 2),
                Text('Mis Hábitos',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppTheme.textPrimary(context), letterSpacing: -0.5)),
                const SizedBox(height: 3),
                Consumer<HabitProvider>(
                  builder: (_, p, _) => Text(
                    '${p.displayedCount} de ${p.totalRecords} hábito${p.totalRecords != 1 ? 's' : ''}',
                    style: TextStyle(color: AppTheme.textSec(context), fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          // Search button
          Container(
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              color: _showSearch ? AppTheme.primary.withAlpha(20) : AppTheme.cardBg(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _showSearch ? AppTheme.primary.withAlpha(60) : AppTheme.border(context)),
            ),
            child: IconButton(
              icon: Icon(_showSearch ? Icons.search_off_rounded : Icons.search_rounded,
                  color: _showSearch ? AppTheme.primary : AppTheme.textSec(context), size: 22),
              onPressed: () {
                setState(() {
                  _showSearch = !_showSearch;
                  if (!_showSearch) {
                    _searchCtrl.clear();
                    context.read<HabitProvider>().setSearchQuery('');
                  }
                });
              },
            ),
          ),
          // Add button
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: AppTheme.primaryGradient),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: AppTheme.primary.withAlpha(60), blurRadius: 16, offset: const Offset(0, 4))],
            ),
            child: IconButton(
              icon: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
              onPressed: () async {
                await Navigator.pushNamed(context, '/create');
                if (mounted) _replay();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: TextField(
          controller: _searchCtrl,
          autofocus: true,
          onChanged: (v) => context.read<HabitProvider>().setSearchQuery(v),
          decoration: InputDecoration(
            hintText: 'Buscar hábito por nombre...',
            prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primary, size: 20),
            suffixIcon: _searchCtrl.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () {
                      _searchCtrl.clear();
                      context.read<HabitProvider>().setSearchQuery('');
                    },
                  )
                : null,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Consumer<HabitProvider>(
      builder: (_, p, _) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(children: [
              Expanded(child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
                _FC(label: 'Activos', icon: Icons.check_circle_outline_rounded, sel: p.isActiveFilter == true, color: AppTheme.success, onTap: () => p.setIsActiveFilter(true)),
                const SizedBox(width: 8),
                _FC(label: 'Inactivos', icon: Icons.archive_outlined, sel: p.isActiveFilter == false, color: AppTheme.error, onTap: () => p.setIsActiveFilter(false)),
                const SizedBox(width: 8),
                _FC(label: 'Todos', icon: Icons.all_inclusive_rounded, sel: p.isActiveFilter == null, color: AppTheme.accent, onTap: () => p.setIsActiveFilter(null)),
              ]))),
              if (p.hasActiveFilters)
                IconButton(icon: const Icon(Icons.filter_alt_off_rounded, color: AppTheme.error, size: 20), onPressed: () { p.clearAllFilters(); _replay(); }),
            ]),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
              _FC(label: 'Diario', icon: Icons.today_rounded, sel: p.frequencyFilter == 'Diario', color: AppTheme.primary, onTap: () => p.setFrequencyFilter(p.frequencyFilter == 'Diario' ? null : 'Diario')),
              const SizedBox(width: 8),
              _FC(label: 'Semanal', icon: Icons.date_range_rounded, sel: p.frequencyFilter == 'Semanal', color: AppTheme.accent, onTap: () => p.setFrequencyFilter(p.frequencyFilter == 'Semanal' ? null : 'Semanal')),
              const SizedBox(width: 8),
              _FC(
                label: p.dateFrom != null ? '${DateFormat('dd/MM').format(p.dateFrom!)} - ${DateFormat('dd/MM').format(p.dateTo ?? DateTime.now())}' : 'Fechas',
                icon: Icons.calendar_month_rounded, sel: p.dateFrom != null, color: AppTheme.warning,
                onTap: () => _pickRange(p),
              ),
              const SizedBox(width: 8),
              _SortBtn(sortBy: p.sortBy, onChanged: (v) => p.setSortBy(v)),
            ])),
          ),
        ],
      ),
    );
  }

  Future<void> _pickRange(HabitProvider p) async {
    final r = await showDateRangePicker(context: context, firstDate: DateTime(2020), lastDate: DateTime.now(),
        initialDateRange: p.dateFrom != null ? DateTimeRange(start: p.dateFrom!, end: p.dateTo ?? DateTime.now()) : null);
    if (r != null) { p.setDateRange(r.start, r.end); } else if (p.dateFrom != null) { p.setDateRange(null, null); }
  }

  Widget _list(HabitProvider p) {
    final habits = p.habits;
    return Column(children: [
      Expanded(
        child: RefreshIndicator(
          onRefresh: () async { await p.loadHabits(page: p.currentPage); _replay(); },
          color: AppTheme.primary,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: habits.length,
            itemBuilder: (_, i) {
              final h = habits[i];
              return _AnimItem(key: ValueKey('h_${h.id}_$_animKey'), index: i, child: HabitCard(
                habit: h, stats: p.getStatsForHabit(h.id), isCheckedToday: p.isCheckedToday(h.id),
                onTap: () async {
                  await Navigator.pushNamed(context, '/detail', arguments: h);
                  if (mounted) { p.loadHabits(page: p.currentPage); _replay(); }
                },
                onDelete: () => _del(p, h.id, h.name),
              ));
            },
          ),
        ),
      ),
      if (p.hasNextPage || p.hasPreviousPage) _pagination(p),
    ]);
  }

  Widget _pagination(HabitProvider p) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      decoration: BoxDecoration(color: AppTheme.cardBg(context), border: Border(top: BorderSide(color: AppTheme.border(context)))),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        _NavBtn(icon: Icons.chevron_left_rounded, enabled: p.hasPreviousPage, onPressed: () { p.loadHabits(page: p.currentPage - 1); _replay(); }),
        const SizedBox(width: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(color: AppTheme.cardBgE(context), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppTheme.border(context))),
          child: Text('Página ${p.currentPage}', style: TextStyle(color: AppTheme.textPrimary(context), fontSize: 13)),
        ),
        const SizedBox(width: 14),
        _NavBtn(icon: Icons.chevron_right_rounded, enabled: p.hasNextPage, onPressed: () { p.loadHabits(page: p.currentPage + 1); _replay(); }),
      ]),
    );
  }

  Widget _shimmer(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppTheme.cardBg(context),
      highlightColor: AppTheme.cardBgE(context),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20), itemCount: 5,
        itemBuilder: (_, _) => Container(height: 100, margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16))),
      ),
    );
  }

  Widget _error(HabitProvider p) {
    return Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 64, height: 64, decoration: BoxDecoration(color: AppTheme.error.withAlpha(20), borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.error_outline_rounded, size: 32, color: AppTheme.error)),
      const SizedBox(height: 16),
      Text('Algo salió mal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textPrimary(context))),
      const SizedBox(height: 8),
      Text(p.errorMessage, textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textSec(context), fontSize: 13)),
      const SizedBox(height: 20),
      ElevatedButton.icon(onPressed: () => p.loadHabits(), icon: const Icon(Icons.refresh_rounded, size: 18), label: const Text('Reintentar')),
    ])));
  }

  void _del(HabitProvider p, int id, String name) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Eliminar hábito'),
      content: Text('¿Eliminar "$name"?\nEl hábito se desactivará.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancelar', style: TextStyle(color: AppTheme.textSec(context)))),
        ElevatedButton(
          onPressed: () async {
            Navigator.pop(ctx);
            final ok = await p.removeHabit(id);
            if (ok && mounted) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('"$name" eliminado'))); _replay(); }
          },
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
          child: const Text('Eliminar'),
        ),
      ],
    ));
  }
}

// ═══════════════════════════════════════════

class _FC extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool sel;
  final Color color;
  final VoidCallback onTap;
  const _FC({required this.label, required this.icon, required this.sel, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: onTap, child: AnimatedContainer(
      duration: const Duration(milliseconds: 200), curve: Curves.easeOut,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: sel ? color.withAlpha(25) : AppTheme.cardBg(context),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: sel ? color.withAlpha(100) : AppTheme.border(context), width: sel ? 1.5 : 1),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: sel ? color : AppTheme.textMut(context), size: 16),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: sel ? color : AppTheme.textSec(context), fontSize: 12, fontWeight: sel ? FontWeight.w600 : FontWeight.w500)),
      ]),
    ));
  }
}

class _SortBtn extends StatelessWidget {
  final String sortBy;
  final ValueChanged<String> onChanged;
  const _SortBtn({required this.sortBy, required this.onChanged});

  String get _label => switch (sortBy) { 'newest' => '↓ Recientes', 'oldest' => '↑ Antiguos', 'highest_pct' => '↓ Mayor %', 'lowest_pct' => '↑ Menor %', 'name' => 'A-Z', _ => 'Ordenar' };

  @override
  Widget build(BuildContext context) {
    final active = sortBy != 'newest';
    return PopupMenuButton<String>(
      onSelected: onChanged, offset: const Offset(0, 40),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppTheme.secondary.withAlpha(25) : AppTheme.cardBg(context),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: active ? AppTheme.secondary.withAlpha(100) : AppTheme.border(context)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.sort_rounded, color: active ? AppTheme.secondary : AppTheme.textMut(context), size: 16),
          const SizedBox(width: 6),
          Text(_label, style: TextStyle(color: active ? AppTheme.secondary : AppTheme.textSec(context), fontSize: 12, fontWeight: FontWeight.w500)),
        ]),
      ),
      itemBuilder: (_) => [
        _si('newest', '↓ Más recientes'), _si('oldest', '↑ Más antiguos'),
        _si('highest_pct', '↓ Mayor cumplimiento'), _si('lowest_pct', '↑ Menor cumplimiento'),
        _si('name', 'Alfabético (A-Z)'),
      ],
    );
  }

  PopupMenuItem<String> _si(String v, String l) => PopupMenuItem(value: v, child: Text(l,
      style: TextStyle(color: sortBy == v ? AppTheme.secondary : null, fontWeight: sortBy == v ? FontWeight.w600 : null)));
}

class _AnimItem extends StatelessWidget {
  final int index;
  final Widget child;
  const _AnimItem({super.key, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 350 + (index * 60)),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Transform.translate(offset: Offset(0, 20 * (1 - v)), child: Opacity(opacity: v, child: child)),
      child: child,
    );
  }
}

class _NavBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onPressed;
  const _NavBtn({required this.icon, required this.enabled, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onPressed : null,
      child: Container(
        width: 38, height: 38,
        decoration: BoxDecoration(
          color: enabled ? AppTheme.primary.withAlpha(20) : AppTheme.cardBgE(context),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: enabled ? AppTheme.primary.withAlpha(60) : AppTheme.border(context)),
        ),
        child: Icon(icon, color: enabled ? AppTheme.primary : AppTheme.textMut(context).withAlpha(60), size: 22),
      ),
    );
  }
}
