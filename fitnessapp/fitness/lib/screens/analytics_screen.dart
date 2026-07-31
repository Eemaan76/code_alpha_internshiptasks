import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../data/fitness_repository.dart';
import '../models/fitness_entry.dart';
import '../widgets/animated_progress_ring.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key, required this.repository});
  final FitnessRepository repository;

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  late Future<List<FitnessEntry>> _entriesFuture;

  @override
  void initState() {
    super.initState();
    _entriesFuture = widget.repository.loadEntries();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070707),
      appBar: AppBar(
        title: Text('Analytics', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
      ),
      body: FutureBuilder<List<FitnessEntry>>(
        future: _entriesFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFFFA000)));
          }
          final entries = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              _buildStreakCard(entries),
              const SizedBox(height: 16),
              _buildMonthlyChart(entries),
              const SizedBox(height: 16),
              _buildSummaryCards(entries),
              const SizedBox(height: 16),
              _buildAverages(entries),
            ],
          );
        },
      ),
    );
  }

  int _streakDays(List<FitnessEntry> entries) {
    if (entries.isEmpty) return 0;
    final dates = entries.map((e) => DateTime(e.timestamp.year, e.timestamp.month, e.timestamp.day)).toSet().toList();
    dates.sort((a, b) => b.compareTo(a));
    int streak = 1;
    for (var i = 1; i < dates.length; i++) {
      if (dates[i - 1].difference(dates[i]).inDays == 1) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  double _avgForType(List<FitnessEntry> entries, FitnessActivityType type) {
    final filtered = entries.where((e) => e.activityType == type).toList();
    if (filtered.isEmpty) return 0;
    return filtered.fold(0.0, (s, e) => s + e.value) / filtered.length;
  }

  String _bestDay(List<FitnessEntry> entries, FitnessActivityType type) {
    final byDay = <String, double>{};
    for (final entry in entries.where((e) => e.activityType == type)) {
      final d = DateFormat('MMM dd').format(entry.timestamp);
      byDay[d] = (byDay[d] ?? 0) + entry.value;
    }
    if (byDay.isEmpty) return 'N/A';
    return byDay.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  Widget _buildStreakCard(List<FitnessEntry> entries) {
    final streak = _streakDays(entries);
    final bestStreak = entries.isEmpty ? 0 : _streakDays(entries);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF171717).withValues(alpha: 0.96), const Color(0xFF22170A).withValues(alpha: 0.9)],
        ),
      ),
      child: Row(
        children: [
          AnimatedProgressRing(
            progress: (streak / 30).clamp(0.0, 1.0),
            size: 90,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('$streak', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
                Text('days', style: GoogleFonts.poppins(fontSize: 10, color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Current Streak', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 4),
              Text('Best: $bestStreak days', style: GoogleFonts.poppins(color: Colors.white70)),
              const SizedBox(height: 8),
              Icon(streak > 0 ? Icons.local_fire_department_rounded : Icons.whatshot_outlined,
                  color: streak > 0 ? const Color(0xFFFFA000) : Colors.white38),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyChart(List<FitnessEntry> entries) {
    final byMonth = <String, double>{};
    for (final entry in entries.where((e) => e.activityType == FitnessActivityType.steps || e.activityType == FitnessActivityType.workout)) {
      final key = DateFormat('MMM').format(entry.timestamp);
      byMonth[key] = (byMonth[key] ?? 0) + entry.value;
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF171717).withValues(alpha: 0.96), const Color(0xFF22170A).withValues(alpha: 0.9)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Monthly Activity', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                gridData: FlGridData(show: true, drawVerticalLine: false,
                  getDrawingHorizontalLine: (v) => FlLine(color: Colors.white.withValues(alpha: 0.09), strokeWidth: 1)),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 36,
                    getTitlesWidget: (v, m) => Text('${v.toInt()}', style: GoogleFonts.poppins(fontSize: 10, color: Colors.white54)))),
                  bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28,
                    getTitlesWidget: (v, m) {
                      final labels = byMonth.keys.toList();
                      final i = v.toInt();
                      if (i < 0 || i >= labels.length) return const SizedBox.shrink();
                      return Padding(padding: const EdgeInsets.only(top: 8),
                        child: Text(labels[i], style: GoogleFonts.poppins(fontSize: 10, color: Colors.white54)));
                    })),
                ),
                barGroups: byMonth.entries.toList().asMap().entries.map((e) => BarChartGroupData(
                  x: e.key,
                  barRods: [BarChartRodData(toY: e.value.value, width: 16,
                    borderRadius: BorderRadius.circular(10),
                    gradient: const LinearGradient(colors: [Color(0xFFFFB300), Color(0xFFFF6A00)]))],
                )).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(List<FitnessEntry> entries) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF171717).withValues(alpha: 0.96), const Color(0xFF22170A).withValues(alpha: 0.9)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Best Day', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 12),
          _summaryRow('Steps', _bestDay(entries, FitnessActivityType.steps)),
          _summaryRow('Workout', _bestDay(entries, FitnessActivityType.workout)),
          _summaryRow('Calories', _bestDay(entries, FitnessActivityType.calories)),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(label, style: GoogleFonts.poppins(color: Colors.white70)),
          const Spacer(),
          Text(value, style: GoogleFonts.poppins(color: const Color(0xFFFFA000), fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildAverages(List<FitnessEntry> entries) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF171717).withValues(alpha: 0.96), const Color(0xFF22170A).withValues(alpha: 0.9)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Averages', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 12),
          _summaryRow('Avg steps/day', _avgForType(entries, FitnessActivityType.steps).toStringAsFixed(0)),
          _summaryRow('Avg workout', '${_avgForType(entries, FitnessActivityType.workout).toStringAsFixed(0)} min'),
          _summaryRow('Avg calories', '${_avgForType(entries, FitnessActivityType.calories).toStringAsFixed(0)} kcal'),
          _summaryRow('Total entries', '${entries.length}'),
        ],
      ),
    );
  }
}
