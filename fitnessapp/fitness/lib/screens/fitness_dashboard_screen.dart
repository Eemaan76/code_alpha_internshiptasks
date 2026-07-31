import 'package:fl_chart/fl_chart.dart';
import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/fitness_profile_store.dart';
import '../data/fitness_repository.dart';
import '../models/fitness_entry.dart';

Widget buildGlassCard({required Widget child, EdgeInsetsGeometry padding = const EdgeInsets.all(18)}) {
  return Container(
    padding: padding,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFF171717).withValues(alpha: 0.96),
          const Color(0xFF22170A).withValues(alpha: 0.9),
        ],
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFFFFA000).withValues(alpha: 0.14),
          blurRadius: 28,
          offset: const Offset(0, 18),
        ),
      ],
    ),
    child: child,
  );
}

class FitnessDashboardScreen extends StatefulWidget {
  const FitnessDashboardScreen({super.key, required this.repository});

  final FitnessRepository repository;

  @override
  State<FitnessDashboardScreen> createState() => _FitnessDashboardScreenState();
}

class _DashboardData {
  const _DashboardData({
    required this.entries,
    required this.profile,
    required this.goals,
    required this.reminders,
  });

  final List<FitnessEntry> entries;
  final FitnessProfile profile;
  final FitnessGoals goals;
  final List<FitnessReminder> reminders;
}

class _FitnessDashboardScreenState extends State<FitnessDashboardScreen> {
  late Future<_DashboardData> _dashboardFuture;
  final List<GlobalKey<FlipCardState>> _flipKeys = List.generate(3, (_) => GlobalKey<FlipCardState>());
  FitnessActivityType? _historyFilter;
  DateTime _selectedDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    _dashboardFuture = _loadDashboardData();
  }


  Future<_DashboardData> _loadDashboardData() async {
    final results = await Future.wait<dynamic>([
      widget.repository.loadEntries(),
      FitnessAppStore.loadProfile(),
      FitnessAppStore.loadGoals(),
      FitnessAppStore.loadReminders(),
    ]);

    return _DashboardData(
      entries: results[0] as List<FitnessEntry>,
      profile: results[1] as FitnessProfile,
      goals: results[2] as FitnessGoals,
      reminders: results[3] as List<FitnessReminder>,
    );
  }

  void _reloadDashboard() {
    setState(() {
      _dashboardFuture = _loadDashboardData();
    });
  }

  Future<void> _refresh() async {
    _reloadDashboard();
    await _dashboardFuture;
  }

  Future<void> _saveEntries(List<FitnessEntry> entries) async {
    await widget.repository.saveEntries(entries);
    _reloadDashboard();
  }

  Future<void> _openEntrySheet({FitnessEntry? initialEntry}) async {
    final result = await showModalBottomSheet<FitnessEntry>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _EntryEditorSheet(initialEntry: initialEntry),
    );

    if (result == null) {
      return;
    }

    final data = await _dashboardFuture;
    final updated = [result, ...data.entries.where((entry) => entry.id != result.id)];
    await _saveEntries(updated);
  }

  DateTime _dateOnly(DateTime dateTime) => DateTime(dateTime.year, dateTime.month, dateTime.day);

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  List<FitnessEntry> _sortedEntries(List<FitnessEntry> entries) {
    final sorted = [...entries];
    sorted.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sorted;
  }

  double _totalForDay(List<FitnessEntry> entries, DateTime day, FitnessActivityType type) {
    return entries.where((entry) {
      return _isSameDay(entry.timestamp, day) && entry.activityType == type;
    }).fold<double>(0, (sum, entry) => sum + entry.value);
  }

  double _totalForToday(List<FitnessEntry> entries, FitnessActivityType type) {
    return _totalForDay(entries, DateTime.now(), type);
  }

  double _weeklyTotal(List<FitnessEntry> entries, FitnessActivityType type) {
    final threshold = DateTime.now().subtract(const Duration(days: 6));
    return entries
        .where((entry) => !entry.timestamp.isBefore(threshold) && entry.activityType == type)
        .fold<double>(0, (sum, entry) => sum + entry.value);
  }

  double _weeklyWater(List<FitnessEntry> entries) => _weeklyTotal(entries, FitnessActivityType.water);

  double _weeklyCalories(List<FitnessEntry> entries) => _weeklyTotal(entries, FitnessActivityType.calories);

  Map<String, double> _weeklyBuckets(List<FitnessEntry> entries, FitnessActivityType type) {
    final buckets = <String, double>{};
    final now = DateTime.now();
    for (var index = 6; index >= 0; index--) {
      final day = _dateOnly(now).subtract(Duration(days: index));
      final key = _dayLabel(day);
      final value = entries
          .where((entry) =>
              entry.activityType == type &&
              entry.timestamp.year == day.year &&
              entry.timestamp.month == day.month &&
              entry.timestamp.day == day.day)
          .fold<double>(0, (sum, entry) => sum + entry.value);
      buckets[key] = value;
    }
    return buckets;
  }

  String _dayLabel(DateTime date) {
    const labels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return labels[date.weekday % 7];
  }

  Widget _metricFlipCard({
    required GlobalKey<FlipCardState> flipKey,
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color accent,
    required String frontHint,
  }) {
    return FlipCard(
      key: flipKey,
      direction: FlipDirection.HORIZONTAL,
      flipOnTouch: true,
      front: buildGlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: accent),
                ),
                const Spacer(),
                Text(
                  frontHint,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      back: buildGlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70)),
            Text(
              'Tap to flip back and compare with your target.\nUse the action button to log more data.',
              style: GoogleFonts.poppins(fontSize: 13, height: 1.35, color: Colors.white),
            ),
            Align(alignment: Alignment.centerRight, child: Icon(icon, size: 42, color: accent)),
          ],
        ),
      ),
    );
  }

  List<BarChartGroupData> _chartBars(Map<String, double> values) {
    final bars = <BarChartGroupData>[];
    var index = 0;
    values.forEach((label, value) {
      bars.add(
        BarChartGroupData(
          x: index,
          barRods: [
            BarChartRodData(
              toY: value,
              width: 14,
              borderRadius: BorderRadius.circular(10),
              gradient: const LinearGradient(
                colors: [Color(0xFFFFB300), Color(0xFFFF6A00)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ],
        ),
      );
      index += 1;
    });
    return bars;
  }

  List<FitnessEntry> _entriesForSelectedDay(List<FitnessEntry> entries) {
    final selected = _dateOnly(_selectedDay);
    final filtered = entries.where((entry) {
      final sameDay = entry.timestamp.year == selected.year && entry.timestamp.month == selected.month && entry.timestamp.day == selected.day;
      final typeMatches = _historyFilter == null || entry.activityType == _historyFilter;
      return sameDay && typeMatches;
    }).toList();
    filtered.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return filtered;
  }

  Future<void> _editProfile(FitnessProfile profile) async {
    final nameController = TextEditingController(text: profile.name);
    final ageController = TextEditingController(text: profile.age.toString());
    final weightController = TextEditingController(text: profile.weightKg.toStringAsFixed(1));
    final heightController = TextEditingController(text: profile.heightCm.toStringAsFixed(0));

    final updated = await showDialog<FitnessProfile>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: Text('Edit profile', style: GoogleFonts.poppins(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dialogField(nameController, 'Name'),
              const SizedBox(height: 10),
              _dialogField(ageController, 'Age', keyboardType: TextInputType.number),
              const SizedBox(height: 10),
              _dialogField(weightController, 'Weight (kg)', keyboardType: TextInputType.number),
              const SizedBox(height: 10),
              _dialogField(heightController, 'Height (cm)', keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFA000), foregroundColor: Colors.black),
            onPressed: () {
              final age = int.tryParse(ageController.text.trim()) ?? profile.age;
              final weight = double.tryParse(weightController.text.trim()) ?? profile.weightKg;
              final height = double.tryParse(heightController.text.trim()) ?? profile.heightCm;
              Navigator.pop(
                context,
                FitnessProfile(
                  name: nameController.text.trim().isEmpty ? profile.name : nameController.text.trim(),
                  age: age,
                  weightKg: weight,
                  heightCm: height,
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (updated != null) {
      await FitnessAppStore.saveProfile(updated);
      _reloadDashboard();
    }
  }

  Future<void> _editGoals(FitnessGoals goals) async {
    final stepController = TextEditingController(text: goals.stepGoal.toStringAsFixed(0));
    final workoutController = TextEditingController(text: goals.workoutGoal.toStringAsFixed(0));
    final calorieController = TextEditingController(text: goals.calorieGoal.toStringAsFixed(0));
    final waterController = TextEditingController(text: goals.waterGoal.toStringAsFixed(1));

    final updated = await showDialog<FitnessGoals>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: Text('Edit goals', style: GoogleFonts.poppins(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dialogField(stepController, 'Step goal'),
              const SizedBox(height: 10),
              _dialogField(workoutController, 'Workout minutes'),
              const SizedBox(height: 10),
              _dialogField(calorieController, 'Calories goal'),
              const SizedBox(height: 10),
              _dialogField(waterController, 'Water goal (L)', keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFA000), foregroundColor: Colors.black),
            onPressed: () {
              Navigator.pop(
                context,
                FitnessGoals(
                  stepGoal: double.tryParse(stepController.text.trim()) ?? goals.stepGoal,
                  workoutGoal: double.tryParse(workoutController.text.trim()) ?? goals.workoutGoal,
                  calorieGoal: double.tryParse(calorieController.text.trim()) ?? goals.calorieGoal,
                  waterGoal: double.tryParse(waterController.text.trim()) ?? goals.waterGoal,
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (updated != null) {
      await FitnessAppStore.saveGoals(updated);
      _reloadDashboard();
    }
  }

  Future<void> _toggleReminder(FitnessReminder reminder, bool enabled, List<FitnessReminder> reminders) async {
    final updated = reminders.map((item) {
      if (item == reminder) {
        return item.copyWith(enabled: enabled);
      }
      return item;
    }).toList();
    await FitnessAppStore.saveReminders(updated);
    _reloadDashboard();
  }

  Future<void> _addReminder(List<FitnessReminder> reminders) async {
    final labelController = TextEditingController(text: 'Hydration reminder');
    final timeController = TextEditingController(text: '09:00 PM');

    final updatedReminder = await showDialog<FitnessReminder>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: Text('Add reminder', style: GoogleFonts.poppins(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dialogField(labelController, 'Reminder title'),
            const SizedBox(height: 10),
            _dialogField(timeController, 'Time label, e.g. 07:00 PM'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFA000), foregroundColor: Colors.black),
            onPressed: () {
              Navigator.pop(
                context,
                FitnessReminder(
                  label: labelController.text.trim().isEmpty ? 'Reminder' : labelController.text.trim(),
                  timeLabel: timeController.text.trim().isEmpty ? '09:00 PM' : timeController.text.trim(),
                  enabled: true,
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (updatedReminder != null) {
      final updated = [updatedReminder, ...reminders];
      await FitnessAppStore.saveReminders(updated);
      _reloadDashboard();
    }
  }

  Widget _dialogField(
    TextEditingController controller,
    String label, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.06),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _calendarChip(DateTime date, {required VoidCallback onTap}) {
    final selected = _isSameDay(date, _selectedDay);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 66,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: selected ? const Color(0xFFFFA000) : Colors.white.withValues(alpha: 0.06),
          border: Border.all(color: selected ? Colors.transparent : Colors.white.withValues(alpha: 0.08)),
        ),
        child: Column(
          children: [
            Text(
              _dayLabel(date),
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.black : Colors.white70,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              date.day.toString(),
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.black : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFF070707),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEntrySheet(),
        backgroundColor: const Color(0xFFFFA000),
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: Text('Log Activity', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.15,
            colors: [Color(0xFF231500), Color(0xFF090909), Color(0xFF050505)],
          ),
        ),
        child: SafeArea(
          child: FutureBuilder<_DashboardData>(
            future: _dashboardFuture,
            builder: (context, snapshot) {
              final data = snapshot.data ?? _DashboardData(
                entries: <FitnessEntry>[],
                profile: FitnessProfile.defaults(),
                goals: FitnessGoals.defaults(),
                reminders: <FitnessReminder>[],
              );

              final entries = _sortedEntries(data.entries);
              final todaySteps = _totalForToday(entries, FitnessActivityType.steps);
              final todayWorkout = _totalForToday(entries, FitnessActivityType.workout);
              final todayCalories = _totalForToday(entries, FitnessActivityType.calories);
              final todayWater = _totalForToday(entries, FitnessActivityType.water);
              final weekSteps = _weeklyTotal(entries, FitnessActivityType.steps);
              final weeklyCalories = _weeklyCalories(entries);
              final weeklyWater = _weeklyWater(entries);
              final chartData = _weeklyBuckets(entries, FitnessActivityType.calories);
              final selectedEntries = _entriesForSelectedDay(entries);
              final bmi = data.profile.heightCm == 0
                  ? 0.0
                  : data.profile.weightKg / ((data.profile.heightCm / 100) * (data.profile.heightCm / 100));

              return RefreshIndicator(
                onRefresh: _refresh,
                color: const Color(0xFFFFA000),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 96),
                  children: [
                    _HeaderCard(
                      profile: data.profile,
                      bmi: bmi,
                      onEditProfile: () => _editProfile(data.profile),
                    ),
                    const SizedBox(height: 22),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth > 680;
                        final cards = [
                          _metricFlipCard(
                            flipKey: _flipKeys[0],
                            title: 'Today steps',
                            value: todaySteps.toStringAsFixed(0),
                            subtitle: 'Goal ${data.goals.stepGoal.toStringAsFixed(0)} steps',
                            icon: Icons.directions_walk_rounded,
                            accent: const Color(0xFFFFB300),
                            frontHint: 'Flip for tips',
                          ),
                          _metricFlipCard(
                            flipKey: _flipKeys[1],
                            title: 'Workout minutes',
                            value: todayWorkout.toStringAsFixed(0),
                            subtitle: 'Goal ${data.goals.workoutGoal.toStringAsFixed(0)} min',
                            icon: Icons.fitness_center_rounded,
                            accent: const Color(0xFFFF8F00),
                            frontHint: 'Tap to flip',
                          ),
                          _metricFlipCard(
                            flipKey: _flipKeys[2],
                            title: 'Calories burned',
                            value: todayCalories.toStringAsFixed(0),
                            subtitle: 'Goal ${data.goals.calorieGoal.toStringAsFixed(0)} kcal',
                            icon: Icons.local_fire_department_rounded,
                            accent: const Color(0xFFFF6A00),
                            frontHint: 'See insight',
                          ),
                        ];

                        return wide
                            ? Row(
                                children: cards
                                    .map(
                                      (card) => Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 6),
                                          child: AspectRatio(aspectRatio: 1.1, child: card),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              )
                            : Column(
                                children: [
                                  SizedBox(height: 160, child: cards[0]),
                                  const SizedBox(height: 14),
                                  SizedBox(height: 160, child: cards[1]),
                                  const SizedBox(height: 14),
                                  SizedBox(height: 160, child: cards[2]),
                                ],
                              );
                      },
                    ),
                    const SizedBox(height: 18),
                    buildGlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('Weekly progress', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
                              const Spacer(),
                              Text('${weekSteps.toStringAsFixed(0)} steps', style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFFFFC845))),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 220,
                            child: BarChart(
                              BarChartData(
                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  getDrawingHorizontalLine: (value) => FlLine(
                                    color: Colors.white.withValues(alpha: 0.09),
                                    strokeWidth: 1,
                                  ),
                                ),
                                borderData: FlBorderData(show: false),
                                barTouchData: BarTouchData(enabled: true),
                                titlesData: FlTitlesData(
                                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 36,
                                      getTitlesWidget: (value, meta) => Text(
                                        value.toInt().toString(),
                                        style: GoogleFonts.poppins(fontSize: 10, color: Colors.white54),
                                      ),
                                    ),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 28,
                                      getTitlesWidget: (value, meta) {
                                        final labels = chartData.keys.toList();
                                        final index = value.toInt();
                                        if (index < 0 || index >= labels.length) {
                                          return const SizedBox.shrink();
                                        }
                                        return Padding(
                                          padding: const EdgeInsets.only(top: 8),
                                          child: Text(labels[index], style: GoogleFonts.poppins(fontSize: 10, color: Colors.white54)),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                barGroups: _chartBars(chartData),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Calories this week: ${weeklyCalories.toStringAsFixed(0)}   |   Water: ${weeklyWater.toStringAsFixed(1)} L',
                            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    buildGlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('Goals', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
                              const Spacer(),
                              TextButton(
                                onPressed: () => _editGoals(data.goals),
                                child: Text('Edit goals', style: GoogleFonts.poppins(color: const Color(0xFFFFC845), fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _GoalBar(label: 'Steps', value: todaySteps, goal: data.goals.stepGoal, color: const Color(0xFFFFB300)),
                          const SizedBox(height: 14),
                          _GoalBar(label: 'Workout', value: todayWorkout, goal: data.goals.workoutGoal, color: const Color(0xFFFF8F00)),
                          const SizedBox(height: 14),
                          _GoalBar(label: 'Calories', value: todayCalories, goal: data.goals.calorieGoal, color: const Color(0xFFFF6A00)),
                          const SizedBox(height: 14),
                          _GoalBar(label: 'Water', value: todayWater, goal: data.goals.waterGoal, color: const Color(0xFFFFD54F)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    buildGlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('Reminders', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
                              const Spacer(),
                              TextButton(
                                onPressed: () => _addReminder(data.reminders),
                                child: Text('Add reminder', style: GoogleFonts.poppins(color: const Color(0xFFFFC845), fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ...data.reminders.map(
                            (reminder) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                                ),
                                child: SwitchListTile(
                                  value: reminder.enabled,
                                  onChanged: (value) => _toggleReminder(reminder, value, data.reminders),
                                  activeThumbColor: const Color(0xFFFFD54F),
                                  title: Text(reminder.label, style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
                                  subtitle: Text(reminder.timeLabel, style: GoogleFonts.poppins(color: Colors.white70)),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    buildGlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('Calendar view', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
                              const Spacer(),
                              Text('Tap a day', style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 74,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemBuilder: (context, index) {
                                final day = _dateOnly(DateTime.now()).subtract(Duration(days: 6 - index));
                                return _calendarChip(day, onTap: () {
                                  setState(() {
                                    _selectedDay = day;
                                  });
                                });
                              },
                              separatorBuilder: (_, _) => const SizedBox(width: 10),
                              itemCount: 7,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    buildGlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('History', style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
                              const Spacer(),
                              Text('${selectedEntries.length} entries', style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: const Text('All'),
                                    selected: _historyFilter == null,
                                    onSelected: (_) {
                                      setState(() {
                                        _historyFilter = null;
                                      });
                                    },
                                    selectedColor: const Color(0xFFFFD54F),
                                    backgroundColor: Colors.white10,
                                    labelStyle: GoogleFonts.poppins(color: _historyFilter == null ? Colors.black : Colors.white),
                                  ),
                                ),
                                ...FitnessActivityType.values.where((type) => type != FitnessActivityType.other).map(
                                      (type) => Padding(
                                        padding: const EdgeInsets.only(right: 8),
                                        child: ChoiceChip(
                                          label: Text(type.label),
                                          selected: _historyFilter == type,
                                          onSelected: (_) {
                                            setState(() {
                                              _historyFilter = type;
                                            });
                                          },
                                          selectedColor: const Color(0xFFFFD54F),
                                          backgroundColor: Colors.white10,
                                          labelStyle: GoogleFonts.poppins(color: _historyFilter == type ? Colors.black : Colors.white),
                                        ),
                                      ),
                                    ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Selected day: ${_dayLabel(_selectedDay)} ${_selectedDay.day}',
                            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
                          ),
                          const SizedBox(height: 12),
                          if (snapshot.connectionState == ConnectionState.waiting && entries.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 36),
                              child: Center(child: CircularProgressIndicator(color: Color(0xFFFFA000))),
                            )
                          else if (selectedEntries.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              child: Text('No logs for this day and filter.', style: GoogleFonts.poppins(color: Colors.white70)),
                            )
                          else
                            ...selectedEntries.map(
                              (entry) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _EntryTile(
                                  entry: entry,
                                  onTap: () => _openEntrySheet(initialEntry: entry),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    required this.profile,
    required this.bmi,
    required this.onEditProfile,
  });

  final FitnessProfile profile;
  final double bmi;
  final VoidCallback onEditProfile;

  @override
  Widget build(BuildContext context) {
    return buildGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD54F), Color(0xFFFF6A00)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Icon(Icons.local_fire_department_rounded, color: Colors.black, size: 30),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile.name, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                    Text(
                      'Age ${profile.age}  |  ${profile.weightKg.toStringAsFixed(1)} kg  |  ${profile.heightCm.toStringAsFixed(0)} cm',
                      style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onEditProfile,
                child: Text('Edit', style: GoogleFonts.poppins(color: const Color(0xFFFFC845), fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('PulseForge', style: GoogleFonts.poppins(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 6),
          Text(
            'Track your steps, workouts, calories, sleep, water, and more with a dark neon dashboard and cloud sync.',
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70, height: 1.5),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _TinyMetricCard(label: 'BMI', value: bmi.toStringAsFixed(1), accent: const Color(0xFFFFA000))),
              const SizedBox(width: 12),
              Expanded(child: _TinyMetricCard(label: 'Daily focus', value: 'Move', accent: const Color(0xFFFF6A00))),
            ],
          ),
        ],
      ),
    );
  }
}

class _TinyMetricCard extends StatelessWidget {
  const _TinyMetricCard({required this.label, required this.value, required this.accent});

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(colors: [accent.withValues(alpha: 0.2), Colors.black.withValues(alpha: 0.2)]),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _GoalBar extends StatelessWidget {
  const _GoalBar({
    required this.label,
    required this.value,
    required this.goal,
    required this.color,
  });

  final String label;
  final double value;
  final double goal;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final progress = goal == 0 ? 0.0 : (value / goal).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
            const Spacer(),
            Text('${value.toStringAsFixed(1)} / ${goal.toStringAsFixed(1)}', style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            minHeight: 10,
            value: progress,
            backgroundColor: Colors.white.withValues(alpha: 0.08),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry, required this.onTap});

  final FitnessEntry entry;
  final VoidCallback onTap;

  Color get _accent {
    return switch (entry.activityType) {
      FitnessActivityType.steps => const Color(0xFFFFD54F),
      FitnessActivityType.workout => const Color(0xFFFFA000),
      FitnessActivityType.calories => const Color(0xFFFF6A00),
      FitnessActivityType.run => const Color(0xFFFFB300),
      FitnessActivityType.cycle => const Color(0xFFFF8F00),
      FitnessActivityType.yoga => const Color(0xFFFFC845),
      FitnessActivityType.water => const Color(0xFF7FDBFF),
      FitnessActivityType.sleep => const Color(0xFFB388FF),
      FitnessActivityType.weight => const Color(0xFFFF9E80),
      FitnessActivityType.heartRate => const Color(0xFFFF8A80),
      FitnessActivityType.meal => const Color(0xFFFFD180),
      FitnessActivityType.other => const Color(0xFFFF9E80),
    };
  }

  IconData get _icon {
    return switch (entry.activityType) {
      FitnessActivityType.steps => Icons.directions_walk_rounded,
      FitnessActivityType.workout => Icons.fitness_center_rounded,
      FitnessActivityType.calories => Icons.local_fire_department_rounded,
      FitnessActivityType.run => Icons.directions_run_rounded,
      FitnessActivityType.cycle => Icons.directions_bike_rounded,
      FitnessActivityType.yoga => Icons.self_improvement_rounded,
      FitnessActivityType.water => Icons.water_drop_rounded,
      FitnessActivityType.sleep => Icons.bedtime_rounded,
      FitnessActivityType.weight => Icons.monitor_weight_rounded,
      FitnessActivityType.heartRate => Icons.favorite_rounded,
      FitnessActivityType.meal => Icons.restaurant_rounded,
      FitnessActivityType.other => Icons.fiber_manual_record_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: const Color(0xFF121212),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: _accent.withValues(alpha: 0.14),
              ),
              child: Icon(_icon, color: _accent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.displayTitle, style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    entry.note.isEmpty ? entry.activityType.label : entry.note,
                    style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${entry.value.toStringAsFixed(entry.value % 1 == 0 ? 0 : 1)} ${entry.activityType.unit}',
                  style: GoogleFonts.poppins(color: _accent, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(TimeOfDay.fromDateTime(entry.timestamp).format(context), style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryEditorSheet extends StatefulWidget {
  const _EntryEditorSheet({this.initialEntry});

  final FitnessEntry? initialEntry;

  @override
  State<_EntryEditorSheet> createState() => _EntryEditorSheetState();
}

class _EntryEditorSheetState extends State<_EntryEditorSheet> {
  late FitnessActivityType _activityType;
  late TextEditingController _titleController;
  late TextEditingController _valueController;
  late TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialEntry;
    _activityType = initial?.activityType ?? FitnessActivityType.workout;
    _titleController = TextEditingController(text: initial?.title ?? '');
    _valueController = TextEditingController(text: (initial?.value ?? 30).toStringAsFixed(0));
    _noteController = TextEditingController(text: initial?.note ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _valueController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0E0E0E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 54,
                    height: 5,
                    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(999)),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  widget.initialEntry == null ? 'Log activity' : 'Edit activity',
                  style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  'Save workout time, exercise type, calories, or other fitness notes.',
                  style: GoogleFonts.poppins(color: Colors.white70),
                ),
                const SizedBox(height: 18),
                _InputLabel(text: 'Activity type'),
                const SizedBox(height: 8),
                _ActivitySelector(
                  value: _activityType,
                  onChanged: (value) => setState(() => _activityType = value),
                ),
                const SizedBox(height: 14),
                _InputLabel(text: 'Title'),
                const SizedBox(height: 8),
                TextField(
                  controller: _titleController,
                  style: const TextStyle(color: Colors.white),
                  decoration: _fieldDecoration('Morning walk'),
                ),
                const SizedBox(height: 14),
                _InputLabel(text: 'Value (${_activityType.unit})'),
                const SizedBox(height: 8),
                TextField(
                  controller: _valueController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: _fieldDecoration('8500'),
                ),
                const SizedBox(height: 14),
                _InputLabel(text: 'Notes'),
                const SizedBox(height: 8),
                TextField(
                  controller: _noteController,
                  maxLines: 3,
                  style: const TextStyle(color: Colors.white),
                  decoration: _fieldDecoration('Arms, core, cardio...'),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _ActionButton(
                        label: 'Cancel',
                        background: Colors.white12,
                        foreground: Colors.white,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ActionButton(
                        label: widget.initialEntry == null ? 'Save record' : 'Update record',
                        gradient: const LinearGradient(colors: [Color(0xFFFFD54F), Color(0xFFFF6A00)]),
                        foreground: Colors.black,
                        onPressed: _save,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white38),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.05),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: const Color(0xFFFFA000).withValues(alpha: 0.85)),
      ),
    );
  }

  void _save() {
    final value = double.tryParse(_valueController.text.trim());
    if (value == null || value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid positive number.')),
      );
      return;
    }

    final entry = FitnessEntry(
      id: widget.initialEntry?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      activityType: _activityType,
      value: value,
      timestamp: widget.initialEntry?.timestamp ?? DateTime.now(),
      title: _titleController.text.trim(),
      note: _noteController.text.trim(),
    );

    Navigator.of(context).pop(entry);
  }
}

class _InputLabel extends StatelessWidget {
  const _InputLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        color: Colors.white70,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _ActivitySelector extends StatelessWidget {
  const _ActivitySelector({required this.value, required this.onChanged});

  final FitnessActivityType value;
  final ValueChanged<FitnessActivityType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: FitnessActivityType.values.map((type) {
        final selected = type == value;
        return ChoiceChip(
          label: Text(type.label),
          selected: selected,
          onSelected: (_) => onChanged(type),
          labelStyle: GoogleFonts.poppins(
            color: selected ? Colors.black : Colors.white,
            fontWeight: FontWeight.w600,
          ),
          selectedColor: const Color(0xFFFFD54F),
          backgroundColor: Colors.white10,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        );
      }).toList(),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.foreground,
    required this.onPressed,
    this.background,
    this.gradient,
  });

  final String label;
  final Color foreground;
  final VoidCallback onPressed;
  final Color? background;
  final LinearGradient? gradient;

  @override
  Widget build(BuildContext context) {
    final decoration = gradient != null
        ? BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(18))
        : BoxDecoration(color: background, borderRadius: BorderRadius.circular(18));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: decoration,
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}