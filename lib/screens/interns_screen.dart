import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';

class InternsScreen extends StatefulWidget {
  const InternsScreen({super.key});

  @override
  State<InternsScreen> createState() => _InternsScreenState();
}

class _InternsScreenState extends State<InternsScreen> {
  int _filterIndex = 0;
  String _searchQuery = '';
  bool _showSearch = false;
  final _searchController = TextEditingController();

  List<Map<String, dynamic>> _allInterns = [];
  bool _loading = true;
  String? _error;

  static const _filters = ['All', 'Active', 'Inactive', 'Completed'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.instance.getInterns();
      if (mounted) {
        setState(() {
          _allInterns = data.cast<Map<String, dynamic>>();
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  List<Map<String, dynamic>> get _filteredInterns {
    var list = _allInterns;
    if (_filterIndex > 0) {
      list = list.where((i) => i['status'] == _filters[_filterIndex]).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((i) =>
          (i['name'] as String).toLowerCase().contains(q) ||
          (i['role'] as String).toLowerCase().contains(q) ||
          (i['department'] as String).toLowerCase().contains(q)).toList();
    }
    return list;
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Active':    return AppTheme.success;
      case 'Inactive':  return AppTheme.danger;
      case 'Completed': return AppTheme.accent;
      default:          return AppTheme.textLight;
    }
  }

  List<Color> _avatarGradient(int index) {
    const gradients = [
      AppTheme.card1, AppTheme.card2, AppTheme.card3,
      AppTheme.card4, AppTheme.card5, AppTheme.card6,
    ];
    return gradients[index % gradients.length];
  }

  void _showDetail(Map<String, dynamic> intern, int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _InternDetailSheet(
        intern: intern,
        gradientColors: _avatarGradient(index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppTheme.background,
        body: Center(child: CircularProgressIndicator(color: AppTheme.primary)),
      );
    }
    if (_error != null) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 52, color: AppTheme.textLight),
              const SizedBox(height: 14),
              Text(_error!, style: const TextStyle(color: AppTheme.textSecondary), textAlign: TextAlign.center),
              const SizedBox(height: 20),
              ElevatedButton.icon(onPressed: _load, icon: const Icon(Icons.refresh_rounded), label: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    final interns = _filteredInterns;
    final all = _allInterns;
    final counts = [
      all.length,
      all.where((i) => i['status'] == 'Active').length,
      all.where((i) => i['status'] == 'Inactive').length,
      all.where((i) => i['status'] == 'Completed').length,
    ];

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        title: _showSearch
            ? TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: const InputDecoration(
                  hintText: 'Search by name, role, department…',
                  border: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                ),
                style: const TextStyle(fontSize: 16, color: AppTheme.textPrimary),
              )
            : const Text('Interns'),
        actions: [
          IconButton(
            icon: Icon(_showSearch ? Icons.close_rounded : Icons.search_rounded),
            onPressed: () => setState(() {
              _showSearch = !_showSearch;
              if (!_showSearch) {
                _searchController.clear();
                _searchQuery = '';
              }
            }),
          ),
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            onPressed: () {},
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppTheme.border, height: 1),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: AppTheme.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.person_add_rounded, color: Colors.white),
      ),
      body: Column(
        children: [
          // ── Summary chips ──────────────────────────────────────
          Container(
            color: AppTheme.surface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                _summaryChip('Total', counts[0], AppTheme.primary),
                const SizedBox(width: 8),
                _summaryChip('Active', counts[1], AppTheme.success),
                const SizedBox(width: 8),
                _summaryChip('Inactive', counts[2], AppTheme.danger),
                const SizedBox(width: 8),
                _summaryChip('Done', counts[3], AppTheme.accent),
              ],
            ),
          ),

          // ── Filter tabs ────────────────────────────────────────
          Container(
            color: AppTheme.surface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: List.generate(_filters.length, (i) {
                final isSelected = _filterIndex == i;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _filterIndex = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: isSelected ? AppTheme.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? AppTheme.primary : AppTheme.border,
                        ),
                      ),
                      child: Text(
                        _filters[i],
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.white : AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          Container(height: 1, color: AppTheme.border),

          // ── List ───────────────────────────────────────────────
          Expanded(
            child: interns.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded, size: 52, color: AppTheme.textLight),
                        SizedBox(height: 12),
                        Text(
                          'No interns found',
                          style: TextStyle(fontSize: 16, color: AppTheme.textSecondary, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                    itemCount: interns.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final intern = interns[i];
                      return _InternCard(
                        intern: intern,
                        gradientColors: _avatarGradient(i),
                        statusColor: _statusColor(intern['status'] as String),
                        onTap: () => _showDetail(intern, i),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _summaryChip(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: color.withValues(alpha: 0.85),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Intern Card ──────────────────────────────────────────────────────────────

class _InternCard extends StatelessWidget {
  final Map<String, dynamic> intern;
  final List<Color> gradientColors;
  final Color statusColor;
  final VoidCallback onTap;

  const _InternCard({
    required this.intern,
    required this.gradientColors,
    required this.statusColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final skills      = (intern['skills'] as List? ?? []).cast<String>();
    final done        = intern['tasksCompleted'] as int? ?? 0;
    final pending     = intern['tasksPending']   as int? ?? 0;
    final checkIn     = (intern['checkInPercentage'] as num? ?? 0).toDouble();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border),
          boxShadow: const [
            BoxShadow(color: Color(0x05000000), blurRadius: 8, offset: Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top row: avatar + name + status ─────────────────
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: gradientColors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      intern['avatar'] as String? ?? '??',
                      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              intern['name'] as String? ?? '',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              intern['status'] as String? ?? '',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: statusColor),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        intern['role'] as String? ?? '',
                        style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // ── Department + project ─────────────────────────────
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    intern['department'] as String? ?? '',
                    style: const TextStyle(fontSize: 11, color: AppTheme.primary, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.work_outline_rounded, size: 13, color: AppTheme.textLight),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    intern['project'] as String? ?? '',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // ── Skills ───────────────────────────────────────────
            Row(
              children: [
                ...skills.take(3).map((s) => Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: _skillChip(s),
                    )),
                if (skills.length > 3) _skillChip('+${skills.length - 3}', isMore: true),
              ],
            ),
            const SizedBox(height: 10),

            const Divider(color: AppTheme.divider, height: 1),
            const SizedBox(height: 10),

            // ── Task + check-in row ──────────────────────────────
            Row(
              children: [
                const Icon(Icons.task_alt_rounded, size: 14, color: AppTheme.success),
                const SizedBox(width: 4),
                Text(
                  '$done done',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                ),
                if (pending > 0) ...[
                  const SizedBox(width: 2),
                  Text('· $pending pending', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                ],
                const Spacer(),
                const Icon(Icons.access_time_rounded, size: 14, color: AppTheme.textLight),
                const SizedBox(width: 4),
                Text(
                  '${checkIn.toStringAsFixed(0)}% on-time',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: checkIn >= 90 ? AppTheme.success : checkIn >= 80 ? AppTheme.warning : AppTheme.danger,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _skillChip(String label, {bool isMore = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: AppTheme.border),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: isMore ? AppTheme.textLight : AppTheme.textSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// ─── Intern Detail Bottom Sheet ───────────────────────────────────────────────

class _InternDetailSheet extends StatelessWidget {
  final Map<String, dynamic> intern;
  final List<Color> gradientColors;

  const _InternDetailSheet({required this.intern, required this.gradientColors});

  Color get _statusColor {
    switch (intern['status'] as String? ?? '') {
      case 'Active':    return AppTheme.success;
      case 'Inactive':  return AppTheme.danger;
      case 'Completed': return AppTheme.accent;
      default:          return AppTheme.textLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    final done     = intern['tasksCompleted'] as int? ?? 0;
    final pending  = intern['tasksPending']   as int? ?? 0;
    final checkIn  = (intern['checkInPercentage'] as num? ?? 0).toDouble();
    final skills   = (intern['skills'] as List? ?? []).cast<String>();
    final total    = done + pending;
    final rate     = total > 0 ? done / total : 0.0;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 4),
            width: 36, height: 4,
            decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)),
          ),

          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header ──────────────────────────────────────
                  Row(
                    children: [
                      Container(
                        width: 58, height: 58,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: gradientColors),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(
                            intern['avatar'] as String? ?? '??',
                            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              intern['name'] as String? ?? '',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              intern['role'] as String? ?? '',
                              style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: _statusColor.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          intern['status'] as String? ?? '',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _statusColor),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ── Info rows ───────────────────────────────────
                  _infoRow(Icons.email_outlined,            'Email',      intern['email']      as String? ?? ''),
                  _infoRow(Icons.phone_outlined,            'Phone',      intern['phone']      as String? ?? ''),
                  _infoRow(Icons.business_outlined,         'Department', intern['department'] as String? ?? ''),
                  _infoRow(Icons.supervisor_account_outlined,'Supervisor',intern['supervisor'] as String? ?? ''),
                  _infoRow(Icons.work_outline_rounded,      'Project',    intern['project']    as String? ?? ''),
                  _infoRow(Icons.calendar_today_outlined,   'Duration',
                    '${intern['joinDate'] ?? ''} – ${intern['endDate'] ?? ''}'),

                  const SizedBox(height: 16),
                  const Divider(color: AppTheme.divider),
                  const SizedBox(height: 16),

                  // ── Performance ─────────────────────────────────
                  const Text('Performance',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                  const SizedBox(height: 12),
                  _progressRow('Task Completion', '$done/$total', rate, gradientColors[0]),
                  const SizedBox(height: 12),
                  _progressRow('Check-in Rate', '$checkIn%', checkIn / 100,
                      checkIn >= 90 ? AppTheme.success : AppTheme.warning),

                  const SizedBox(height: 16),
                  const Divider(color: AppTheme.divider),
                  const SizedBox(height: 16),

                  // ── Skills ──────────────────────────────────────
                  const Text('Skills',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: skills.map((s) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.20)),
                      ),
                      child: Text(s, style: const TextStyle(fontSize: 13, color: AppTheme.primary, fontWeight: FontWeight.w600)),
                    )).toList(),
                  ),
                  const SizedBox(height: 24),

                  // ── Action buttons ──────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.message_outlined, size: 18),
                          label: const Text('Message'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Edit Profile'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: AppTheme.textSecondary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textLight)),
                const SizedBox(height: 1),
                Text(
                  value,
                  style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _progressRow(String label, String valueText, double value, Color color) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
            Text(
              valueText,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value.clamp(0.0, 1.0),
            backgroundColor: AppTheme.border,
            valueColor: AlwaysStoppedAnimation(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}
