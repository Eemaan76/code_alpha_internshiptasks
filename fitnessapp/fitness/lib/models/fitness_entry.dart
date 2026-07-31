import 'dart:convert';

enum FitnessActivityType {
  steps,
  workout,
  calories,
  run,
  cycle,
  yoga,
  water,
  sleep,
  weight,
  heartRate,
  meal,
  other,
}

extension FitnessActivityTypeX on FitnessActivityType {
  String get label => switch (this) {
        FitnessActivityType.steps => 'Steps',
        FitnessActivityType.workout => 'Workout',
        FitnessActivityType.calories => 'Calories',
        FitnessActivityType.run => 'Run',
        FitnessActivityType.cycle => 'Cycle',
        FitnessActivityType.yoga => 'Yoga',
        FitnessActivityType.water => 'Water',
        FitnessActivityType.sleep => 'Sleep',
        FitnessActivityType.weight => 'Weight',
        FitnessActivityType.heartRate => 'Heart rate',
        FitnessActivityType.meal => 'Meal',
        FitnessActivityType.other => 'Other',
      };

  String get unit => switch (this) {
        FitnessActivityType.steps => 'steps',
        FitnessActivityType.workout => 'min',
        FitnessActivityType.calories => 'kcal',
        FitnessActivityType.run => 'km',
        FitnessActivityType.cycle => 'km',
        FitnessActivityType.yoga => 'min',
        FitnessActivityType.water => 'L',
        FitnessActivityType.sleep => 'h',
        FitnessActivityType.weight => 'kg',
        FitnessActivityType.heartRate => 'bpm',
        FitnessActivityType.meal => 'kcal',
        FitnessActivityType.other => 'units',
      };
}

class FitnessEntry {
  const FitnessEntry({
    required this.id,
    required this.activityType,
    required this.value,
    required this.timestamp,
    this.title = '',
    this.note = '',
  });

  final String id;
  final FitnessActivityType activityType;
  final double value;
  final DateTime timestamp;
  final String title;
  final String note;

  String get displayTitle => title.isEmpty ? activityType.label : title;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'activityType': activityType.name,
        'value': value,
        'timestamp': timestamp.toIso8601String(),
        'title': title,
        'note': note,
      };

  factory FitnessEntry.fromMap(Map<String, dynamic> map) {
    return FitnessEntry(
      id: map['id'] as String,
      activityType: FitnessActivityType.values.firstWhere(
        (type) => type.name == map['activityType'],
        orElse: () => FitnessActivityType.other,
      ),
      value: (map['value'] as num).toDouble(),
      timestamp: DateTime.parse(map['timestamp'] as String),
      title: (map['title'] as String?) ?? '',
      note: (map['note'] as String?) ?? '',
    );
  }

  static String encodeList(List<FitnessEntry> entries) =>
      jsonEncode(entries.map((entry) => entry.toMap()).toList());

  static List<FitnessEntry> decodeList(String raw) {
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .cast<Map<String, dynamic>>()
        .map(FitnessEntry.fromMap)
        .toList();
  }
}