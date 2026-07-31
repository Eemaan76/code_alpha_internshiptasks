import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:table_calendar/table_calendar.dart';
import '../data/fitness_repository.dart';
import '../models/fitness_entry.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.repository});
  final FitnessRepository repository;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late Future<List<FitnessEntry>> _entriesFuture;
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  CalendarFormat _format = CalendarFormat.week;

  @override
  void initState() {
    super.initState();
    _entriesFuture = widget.repository.loadEntries();
  }

  Map<DateTime, List<FitnessEntry>> _groupByDay(List<FitnessEntry> entries) {
    final map = <DateTime, List<FitnessEntry>>{};
    for (final entry in entries) {
      final day = DateTime(entry.timestamp.year, entry.timestamp.month, entry.timestamp.day);
      map.putIfAbsent(day, () => []).add(entry);
    }
    return map;
  }

  bool _hasEntryOnDay(Map<DateTime, List<FitnessEntry>> grouped, DateTime day) {
    return grouped.containsKey(DateTime(day.year, day.month, day.day));
  }

  List<FitnessEntry> _entriesForDay(Map<DateTime, List<FitnessEntry>> grouped, DateTime day) {
    return grouped[DateTime(day.year, day.month, day.day)] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070707),
      appBar: AppBar(
        title: Text('Calendar', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
      ),
      body: FutureBuilder<List<FitnessEntry>>(
        future: _entriesFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFFFA000)));
          }
          final entries = snapshot.data!;
          final grouped = _groupByDay(entries);

          return Column(
            children: [
              Container(
                margin: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [const Color(0xFF171717).withValues(alpha: 0.96), const Color(0xFF22170A).withValues(alpha: 0.9)],
                  ),
                ),
                child: TableCalendar(
                  firstDay: DateTime(2020),
                  lastDay: DateTime.now().add(const Duration(days: 365)),
                  focusedDay: _focusedDay,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  calendarFormat: _format,
                  onFormatChanged: (format) => setState(() => _format = format),
                  onDaySelected: (selected, focused) {
                    setState(() {
                      _selectedDay = selected;
                      _focusedDay = focused;
                    });
                  },
                  onPageChanged: (focused) => _focusedDay = focused,
                  calendarStyle: CalendarStyle(
                    todayDecoration: BoxDecoration(color: const Color(0xFFFFA000).withValues(alpha: 0.3), shape: BoxShape.circle),
                    selectedDecoration: const BoxDecoration(color: Color(0xFFFFA000), shape: BoxShape.circle),
                    defaultTextStyle: const TextStyle(color: Colors.white),
                    weekendTextStyle: const TextStyle(color: Colors.white70),
                    outsideTextStyle: const TextStyle(color: Colors.white38),
                    markerDecoration: const BoxDecoration(color: Color(0xFFFFA000), shape: BoxShape.circle),
                  ),
                  headerStyle: HeaderStyle(
                    titleTextStyle: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                    formatButtonTextStyle: GoogleFonts.poppins(color: Colors.black, fontWeight: FontWeight.w600),
                    formatButtonDecoration: BoxDecoration(
                      color: const Color(0xFFFFA000),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    leftChevronIcon: const Icon(Icons.chevron_left, color: Colors.white),
                    rightChevronIcon: const Icon(Icons.chevron_right, color: Colors.white),
                  ),
                  calendarBuilders: CalendarBuilders(
                    markerBuilder: (context, day, events) {
                      if (_hasEntryOnDay(grouped, day)) {
                        return Positioned(
                          bottom: 1,
                          child: Container(
                            width: 6, height: 6,
                            decoration: const BoxDecoration(color: Color(0xFFFFA000), shape: BoxShape.circle),
                          ),
                        );
                      }
                      return null;
                    },
                  ),
                  availableGestures: AvailableGestures.all,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _buildDayEntries(grouped),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDayEntries(Map<DateTime, List<FitnessEntry>> grouped) {
    final dayEntries = _entriesForDay(grouped, _selectedDay);
    if (dayEntries.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 48, color: Colors.white38),
            const SizedBox(height: 12),
            Text('No entries for this day', style: GoogleFonts.poppins(color: Colors.white70)),
            if (_selectedDay.isBefore(DateTime.now().subtract(const Duration(days: 1))))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('Missed workout? Log it to keep your streak!',
                    style: GoogleFonts.poppins(color: Colors.redAccent, fontSize: 12)),
              ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 96),
      itemCount: dayEntries.length,
      itemBuilder: (context, index) {
        final entry = dayEntries[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: const Color(0xFF121212),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Row(
            children: [
              Icon(_iconFor(entry.activityType), color: _colorFor(entry.activityType), size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(entry.displayTitle, style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
              ),
              Text('${entry.value.toStringAsFixed(0)} ${entry.activityType.unit}',
                  style: GoogleFonts.poppins(color: _colorFor(entry.activityType), fontWeight: FontWeight.w600)),
            ],
          ),
        );
      },
    );
  }

  IconData _iconFor(FitnessActivityType type) => switch (type) {
    FitnessActivityType.steps => Icons.directions_walk_rounded,
    FitnessActivityType.workout => Icons.fitness_center_rounded,
    FitnessActivityType.calories => Icons.local_fire_department_rounded,
    FitnessActivityType.water => Icons.water_drop_rounded,
    FitnessActivityType.sleep => Icons.bedtime_rounded,
    FitnessActivityType.weight => Icons.monitor_weight_rounded,
    FitnessActivityType.heartRate => Icons.favorite_rounded,
    FitnessActivityType.meal => Icons.restaurant_rounded,
    _ => Icons.fiber_manual_record_rounded,
  };

  Color _colorFor(FitnessActivityType type) => switch (type) {
    FitnessActivityType.steps => const Color(0xFFFFD54F),
    FitnessActivityType.workout => const Color(0xFFFFA000),
    FitnessActivityType.calories => const Color(0xFFFF6A00),
    FitnessActivityType.water => const Color(0xFF7FDBFF),
    FitnessActivityType.sleep => const Color(0xFFB388FF),
    FitnessActivityType.weight => const Color(0xFFFF9E80),
    FitnessActivityType.heartRate => const Color(0xFFFF8A80),
    FitnessActivityType.meal => const Color(0xFFFFD180),
    _ => const Color(0xFFFF9E80),
  };
}
