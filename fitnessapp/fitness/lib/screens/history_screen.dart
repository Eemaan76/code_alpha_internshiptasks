import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../data/fitness_repository.dart';
import '../models/fitness_entry.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.repository});
  final FitnessRepository repository;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<FitnessEntry> _allEntries = [];
  List<FitnessEntry> _filteredEntries = [];
  bool _loading = true;
  final _searchController = TextEditingController();
  FitnessActivityType? _typeFilter;
  DateTimeRange? _dateRange;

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
    final entries = await widget.repository.loadEntries();
    entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    setState(() {
      _allEntries = entries;
      _filteredEntries = List.from(entries);
      _loading = false;
    });
  }

  void _applyFilters() {
    var filtered = List<FitnessEntry>.from(_allEntries);
    if (_typeFilter != null) {
      filtered = filtered.where((e) => e.activityType == _typeFilter).toList();
    }
    if (_dateRange != null) {
      filtered = filtered.where((e) =>
          e.timestamp.isAfter(_dateRange!.start.subtract(const Duration(days: 1))) &&
          e.timestamp.isBefore(_dateRange!.end.add(const Duration(days: 1)))).toList();
    }
    final query = _searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      filtered = filtered.where((e) =>
          e.displayTitle.toLowerCase().contains(query) ||
          e.note.toLowerCase().contains(query)).toList();
    }
    setState(() => _filteredEntries = filtered);
  }

  Future<void> _editEntry(FitnessEntry entry) async {
    final result = await showModalBottomSheet<FitnessEntry>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _HistoryEditorSheet(entry: entry),
    );
    if (result != null) {
      final updated = _allEntries.map((e) => e.id == result.id ? result : e).toList();
      await widget.repository.saveEntries(updated);
      await _load();
    }
  }

  Future<void> _deleteEntry(FitnessEntry entry) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF111111),
        title: Text('Delete entry?', style: GoogleFonts.poppins(color: Colors.white)),
        content: Text('This cannot be undone.', style: GoogleFonts.poppins(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      final updated = _allEntries.where((e) => e.id != entry.id).toList();
      await widget.repository.saveEntries(updated);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070707),
      appBar: AppBar(
        title: Text('History', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: () async {
              final range = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
                builder: (ctx, child) => Theme(
                  data: ThemeData.dark().copyWith(colorScheme: const ColorScheme.dark(primary: Color(0xFFFFA000))),
                  child: child!,
                ),
              );
              if (range != null) {
                _dateRange = range;
                _applyFilters();
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search entries...',
                hintStyle: const TextStyle(color: Colors.white38),
                prefixIcon: const Icon(Icons.search, color: Colors.white54),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white54),
                        onPressed: () { _searchController.clear(); _applyFilters(); })
                    : null,
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
              ),
              onChanged: (_) => _applyFilters(),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                ChoiceChip(label: const Text('All'), selected: _typeFilter == null,
                  selectedColor: const Color(0xFFFFD54F), backgroundColor: Colors.white10,
                  labelStyle: GoogleFonts.poppins(color: _typeFilter == null ? Colors.black : Colors.white),
                  onSelected: (_) { setState(() => _typeFilter = null); _applyFilters(); }),
                const SizedBox(width: 8),
                ...FitnessActivityType.values.where((t) => t != FitnessActivityType.other).map((type) =>
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(label: Text(type.label), selected: _typeFilter == type,
                      selectedColor: const Color(0xFFFFD54F), backgroundColor: Colors.white10,
                      labelStyle: GoogleFonts.poppins(color: _typeFilter == type ? Colors.black : Colors.white),
                      onSelected: (_) { setState(() => _typeFilter = type); _applyFilters(); }),
                  )),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (_dateRange != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Chip(
                label: Text('${DateFormat('MMM dd').format(_dateRange!.start)} - ${DateFormat('MMM dd').format(_dateRange!.end)}',
                    style: GoogleFonts.poppins(color: Colors.white)),
                backgroundColor: const Color(0xFFFFA000).withValues(alpha: 0.2),
                deleteIcon: const Icon(Icons.close, color: Colors.white, size: 16),
                onDeleted: () { setState(() => _dateRange = null); _applyFilters(); },
              ),
            ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFFFFA000)))
                : _filteredEntries.isEmpty
                    ? Center(child: Text('No entries found', style: GoogleFonts.poppins(color: Colors.white70)))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(18, 8, 18, 96),
                        itemCount: _filteredEntries.length,
                        itemBuilder: (context, index) {
                          final entry = _filteredEntries[index];
                          return _HistoryTile(
                            entry: entry,
                            onEdit: () => _editEntry(entry),
                            onDelete: () => _deleteEntry(entry),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final FitnessEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _HistoryTile({required this.entry, required this.onEdit, required this.onDelete});

  Color get _accent => switch (entry.activityType) {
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

  IconData get _icon => switch (entry.activityType) {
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

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: const Color(0xFF121212),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), color: _accent.withValues(alpha: 0.14)),
            child: Icon(_icon, color: _accent, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.displayTitle, style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700)),
                Text(DateFormat('MMM dd, yyyy - HH:mm').format(entry.timestamp),
                    style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11)),
              ],
            ),
          ),
          Text('${entry.value.toStringAsFixed(0)} ${entry.activityType.unit}',
              style: GoogleFonts.poppins(color: _accent, fontWeight: FontWeight.w700, fontSize: 13)),
          const SizedBox(width: 8),
          PopupMenuButton(
            color: const Color(0xFF1A1A1A),
            onSelected: (v) => v == 'edit' ? onEdit() : onDelete(),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'edit', child: Text('Edit', style: GoogleFonts.poppins(color: Colors.white))),
              PopupMenuItem(value: 'delete', child: Text('Delete', style: GoogleFonts.poppins(color: Colors.redAccent))),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryEditorSheet extends StatefulWidget {
  final FitnessEntry entry;
  const _HistoryEditorSheet({required this.entry});

  @override
  State<_HistoryEditorSheet> createState() => _HistoryEditorSheetState();
}

class _HistoryEditorSheetState extends State<_HistoryEditorSheet> {
  late TextEditingController _valueController;
  late TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _valueController = TextEditingController(text: widget.entry.value.toStringAsFixed(0));
    _noteController = TextEditingController(text: widget.entry.note);
  }

  @override
  void dispose() {
    _valueController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0E0E0E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 54, height: 5, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(999))),
            const SizedBox(height: 18),
            Text('Edit ${widget.entry.activityType.label}',
                style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 16),
            TextField(
              controller: _valueController,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Value (${widget.entry.activityType.unit})',
                labelStyle: const TextStyle(color: Colors.white54),
                filled: true, fillColor: Colors.white.withValues(alpha: 0.05),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Note',
                labelStyle: const TextStyle(color: Colors.white54),
                filled: true, fillColor: Colors.white.withValues(alpha: 0.05),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel', style: GoogleFonts.poppins(color: Colors.white70)),
                  ),
                ),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final value = double.tryParse(_valueController.text.trim());
                      if (value == null || value <= 0) return;
                      Navigator.pop(context, FitnessEntry(
                        id: widget.entry.id,
                        activityType: widget.entry.activityType,
                        value: value,
                        timestamp: widget.entry.timestamp,
                        title: widget.entry.title,
                        note: _noteController.text.trim(),
                      ));
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFA000), foregroundColor: Colors.black),
                    child: Text('Update', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
