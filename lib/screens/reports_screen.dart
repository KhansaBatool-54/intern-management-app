import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../models/models.dart'; // AppData yahan se aata hai
import '../widgets/common_widgets.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  int _selectedTab = 1;

  final List<String> _tabs = ['Today', 'This Week', 'This Month', 'This Year'];

  final List<Map<String, dynamic>> _summaryData = [
    {'title': 'Total Interns', 'value': '128', 'icon': Icons.people_rounded, 'color': AppTheme.primary},
    {'title': 'Active Projects', 'value': '32', 'icon': Icons.folder_rounded, 'color': AppTheme.accent},
    {'title': 'Tasks Done', 'value': '847', 'icon': Icons.task_alt_rounded, 'color': AppTheme.success},
    {'title': 'Invoices', 'value': '\$24K', 'icon': Icons.receipt_long_rounded, 'color': AppTheme.warning},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.surface,
        title: const Text('Reports & Analytics'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              children: [
                Icon(Icons.download_rounded, color: AppTheme.primary, size: 16),
                SizedBox(width: 4),
                Text('Export', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w600, fontSize: 13)),
              ],
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppTheme.border, height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TabFilter(
              tabs: _tabs,
              selectedIndex: _selectedTab,
              onTabSelected: (i) => setState(() => _selectedTab = i),
            ),
            const SizedBox(height: 20),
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
                    mainAxisExtent: 132,
                  ),
                  itemCount: _summaryData.length,
                  itemBuilder: (ctx, i) {
                    final s = _summaryData[i];
                    return SummaryCard(
                      title: s['title'],
                      value: s['value'],
                      icon: s['icon'],
                      color: s['color'],
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 28),
            const SectionHeader(title: 'Intern Check-in Overview'),
            const SizedBox(height: 8),
            _buildLegendRow(),
            const SizedBox(height: 14),
            _buildLineChartCard(),
            const SizedBox(height: 28),
            const SectionHeader(title: 'Status Breakdown'),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: _buildTaskPieCard()),
                const SizedBox(width: 12),
                Expanded(child: _buildProjectPieCard()),
              ],
            ),
            const SizedBox(height: 28),
            SectionHeader(title: 'Top Performing Interns', actionText: 'View All', onAction: () {}),
            const SizedBox(height: 14),
            // ✅ FIX: DummyData → AppData
            ...AppData.interns.take(5).toList().asMap().entries.map((e) => InternPerformanceCard(
                  name: e.value.name,
                  role: e.value.role,
                  tasksCompleted: e.value.tasksCompleted,
                  checkInPercentage: e.value.checkInPercentage,
                  avatar: e.value.avatar,
                  rank: e.key + 1,
                )),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendRow() {
    return Row(
      children: [
        _dot(AppTheme.success, 'Present'),
        const SizedBox(width: 16),
        _dot(AppTheme.warning, 'Late'),
        const SizedBox(width: 16),
        _dot(AppTheme.danger, 'Absent'),
      ],
    );
  }

  Widget _dot(Color color, String label) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
      ],
    );
  }

  Widget _buildLineChartCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: SizedBox(
        height: 200,
        child: LineChart(LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (v) => const FlLine(color: AppTheme.divider, strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true, reservedSize: 32,
              getTitlesWidget: (v, m) => Text(v.toInt().toString(),
                  style: const TextStyle(fontSize: 10, color: AppTheme.textLight)),
            )),
            bottomTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, m) {
                const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                if (v.toInt() < days.length) {
                  return Text(days[v.toInt()],
                      style: const TextStyle(fontSize: 10, color: AppTheme.textLight));
                }
                return const Text('');
              },
            )),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            _line([82, 78, 85, 80, 88, 70, 75], AppTheme.success),
            _line([10, 14, 8, 12, 7, 15, 11], AppTheme.warning),
            _line([8, 8, 7, 8, 5, 15, 14], AppTheme.danger),
          ],
        )),
      ),
    );
  }

  LineChartBarData _line(List<double> values, Color color) {
    return LineChartBarData(
      spots: values.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
      isCurved: true,
      color: color,
      barWidth: 2.5,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(show: true, color: color.withValues(alpha: 0.08)),
    );
  }

  Widget _buildTaskPieCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Task Status', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppTheme.textPrimary)),
          const SizedBox(height: 14),
          SizedBox(height: 130, child: PieChart(PieChartData(
            sectionsSpace: 2, centerSpaceRadius: 28,
            sections: [
              _pie(45, AppTheme.success),
              _pie(25, AppTheme.primary),
              _pie(20, AppTheme.warning),
              _pie(10, AppTheme.textLight),
            ],
          ))),
          const SizedBox(height: 12),
          _miniDot(AppTheme.success, 'Completed'),
          _miniDot(AppTheme.primary, 'In Progress'),
          _miniDot(AppTheme.warning, 'To Do'),
          _miniDot(AppTheme.textLight, 'On Hold'),
        ],
      ),
    );
  }

  Widget _buildProjectPieCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Project Status', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppTheme.textPrimary)),
          const SizedBox(height: 14),
          SizedBox(height: 130, child: PieChart(PieChartData(
            sectionsSpace: 2, centerSpaceRadius: 28,
            sections: [
              _pie(60, AppTheme.accent),
              _pie(30, AppTheme.success),
              _pie(10, AppTheme.warning),
            ],
          ))),
          const SizedBox(height: 12),
          _miniDot(AppTheme.accent, 'Active'),
          _miniDot(AppTheme.success, 'Completed'),
          _miniDot(AppTheme.warning, 'On Hold'),
        ],
      ),
    );
  }

  PieChartSectionData _pie(double value, Color color) {
    return PieChartSectionData(
      value: value,
      title: '${value.toInt()}%',
      color: color,
      radius: 36,
      titleStyle: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white),
    );
  }

  Widget _miniDot(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}