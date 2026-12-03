import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../widgets/common_widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _stats;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final stats = await ApiService.instance.getDashboardStats();
      if (mounted) setState(() { _stats = stats; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: _buildAppBar(),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
          : _error != null
              ? _buildError()
              : _buildBody(),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off_rounded, size: 52, color: AppTheme.textLight),
          const SizedBox(height: 14),
          Text(_error!, style: const TextStyle(color: AppTheme.textSecondary), textAlign: TextAlign.center),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    final s = _stats!;
    final activities = (s['recentActivities'] as List? ?? []);

    final statCards = [
      {'title': 'Total Interns',    'value': '${s['totalInterns'] ?? 0}',    'percentage': 12.5,  'isUp': true,  'icon': Icons.people_rounded,        'colors': AppTheme.card1},
      {'title': 'Active Interns',   'value': '${s['activeInterns'] ?? 0}',   'percentage': 8.3,   'isUp': true,  'icon': Icons.person_rounded,         'colors': AppTheme.card2},
      {'title': 'Tasks Done',       'value': '${s['tasksDone'] ?? 0}',        'percentage': 18.7,  'isUp': true,  'icon': Icons.task_alt_rounded,       'colors': AppTheme.card3},
      {'title': 'Pending Tasks',    'value': '${s['tasksPending'] ?? 0}',     'percentage': 4.1,   'isUp': false, 'icon': Icons.pending_actions_rounded, 'colors': AppTheme.card4},
      {'title': 'Announcements',    'value': '${s['totalAnnouncements'] ?? 0}', 'percentage': 5.0, 'isUp': true,  'icon': Icons.campaign_rounded,       'colors': AppTheme.card5},
      {'title': 'Completed',        'value': '${s['completedInterns'] ?? 0}', 'percentage': 2.0,  'isUp': true,  'icon': Icons.verified_rounded,       'colors': AppTheme.card6},
    ];

    return RefreshIndicator(
      onRefresh: _load,
      color: AppTheme.primary,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeSection(s),
            const SizedBox(height: 24),
            const SectionHeader(title: 'Overview'),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 1200
                    ? 4
                    : constraints.maxWidth >= 800
                        ? 3
                        : constraints.maxWidth >= 560
                            ? 2
                            : 1;

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: columns == 1 ? 2.5 : 1.6,
                  ),
                  itemCount: statCards.length,
                  itemBuilder: (_, i) {
                    final c = statCards[i];
                    return StatCard(
                      title: c['title'] as String,
                      value: c['value'] as String,
                      percentage: c['percentage'] as double,
                      isUp: c['isUp'] as bool,
                      icon: c['icon'] as IconData,
                      gradientColors: c['colors'] as List<Color>,
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 28),
            SectionHeader(
              title: 'Recent Activities',
              actionText: 'View All',
              onAction: () {},
            ),
            const SizedBox(height: 14),
            if (activities.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text('No recent activity', style: TextStyle(color: AppTheme.textSecondary)),
                ),
              )
            else
              ...activities.map((a) => ActivityItem(
                    name: a['name'] as String? ?? '',
                    action: a['action'] as String? ?? '',
                    time: a['time'] as String? ?? '',
                    avatar: a['avatar'] as String? ?? '??',
                    type: a['type'] as String? ?? 'task',
                  )),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppTheme.surface,
      elevation: 0,
      leading: Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.border),
        ),
        child: const Icon(Icons.menu_rounded, color: AppTheme.textPrimary, size: 20),
      ),
      title: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppTheme.primary, AppTheme.primaryLight]),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'IMS',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14, letterSpacing: 1),
        ),
      ),
      actions: [
        Stack(
          children: [
            Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.border),
              ),
              child: const Icon(Icons.notifications_outlined, color: AppTheme.textPrimary, size: 20),
            ),
            Positioned(
              right: 8, top: 8,
              child: Container(
                width: 8, height: 8,
                decoration: const BoxDecoration(color: AppTheme.danger, shape: BoxShape.circle),
              ),
            ),
          ],
        ),
        Container(
          margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
          child: const CircleAvatar(
            radius: 18,
            backgroundColor: AppTheme.primary,
            child: Text('MA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(color: AppTheme.border, height: 1),
      ),
    );
  }

  Widget _buildWelcomeSection(Map<String, dynamic> s) {
    final active  = s['activeInterns'] ?? 0;
    final pending = s['tasksPending'] ?? 0;
    final total   = s['totalInterns'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.30),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    '👋  Good Morning',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Muhammad Admin',
                  style: TextStyle(
                    color: Colors.white, fontSize: 22,
                    fontWeight: FontWeight.w800, letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'You have $pending pending tasks today',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _quickStat('$active',  'Active'),
                    const SizedBox(width: 16),
                    _quickStat('$pending', 'Pending'),
                    const SizedBox(width: 16),
                    _quickStat('$total',   'Total'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            width: 70, height: 70,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.20),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.dashboard_rounded, color: Colors.white, size: 36),
          ),
        ],
      ),
    );
  }

  Widget _quickStat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
        Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.80), fontSize: 11)),
      ],
    );
  }
}
