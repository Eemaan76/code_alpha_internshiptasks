import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class FitnessProfile {
  const FitnessProfile({
    required this.name,
    required this.age,
    required this.weightKg,
    required this.heightCm,
  });

  final String name;
  final int age;
  final double weightKg;
  final double heightCm;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'name': name,
        'age': age,
        'weightKg': weightKg,
        'heightCm': heightCm,
      };

  factory FitnessProfile.fromMap(Map<String, dynamic> map) {
    return FitnessProfile(
      name: (map['name'] as String?)?.trim().isNotEmpty == true ? map['name'] as String : 'Fitness User',
      age: (map['age'] as num?)?.toInt() ?? 24,
      weightKg: (map['weightKg'] as num?)?.toDouble() ?? 72,
      heightCm: (map['heightCm'] as num?)?.toDouble() ?? 172,
    );
  }

  factory FitnessProfile.defaults() => const FitnessProfile(
        name: 'Fitness User',
        age: 24,
        weightKg: 72,
        heightCm: 172,
      );

  FitnessProfile copyWith({
    String? name,
    int? age,
    double? weightKg,
    double? heightCm,
  }) {
    return FitnessProfile(
      name: name ?? this.name,
      age: age ?? this.age,
      weightKg: weightKg ?? this.weightKg,
      heightCm: heightCm ?? this.heightCm,
    );
  }
}

class FitnessGoals {
  const FitnessGoals({
    required this.stepGoal,
    required this.workoutGoal,
    required this.calorieGoal,
    required this.waterGoal,
  });

  final double stepGoal;
  final double workoutGoal;
  final double calorieGoal;
  final double waterGoal;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'stepGoal': stepGoal,
        'workoutGoal': workoutGoal,
        'calorieGoal': calorieGoal,
        'waterGoal': waterGoal,
      };

  factory FitnessGoals.fromMap(Map<String, dynamic> map) {
    return FitnessGoals(
      stepGoal: (map['stepGoal'] as num?)?.toDouble() ?? 10000,
      workoutGoal: (map['workoutGoal'] as num?)?.toDouble() ?? 45,
      calorieGoal: (map['calorieGoal'] as num?)?.toDouble() ?? 600,
      waterGoal: (map['waterGoal'] as num?)?.toDouble() ?? 2.5,
    );
  }

  factory FitnessGoals.defaults() => const FitnessGoals(
        stepGoal: 10000,
        workoutGoal: 45,
        calorieGoal: 600,
        waterGoal: 2.5,
      );
}

class FitnessReminder {
  const FitnessReminder({
    required this.label,
    required this.timeLabel,
    required this.enabled,
  });

  final String label;
  final String timeLabel;
  final bool enabled;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'label': label,
        'timeLabel': timeLabel,
        'enabled': enabled,
      };

  factory FitnessReminder.fromMap(Map<String, dynamic> map) {
    return FitnessReminder(
      label: (map['label'] as String?)?.trim().isNotEmpty == true ? map['label'] as String : 'Workout reminder',
      timeLabel: (map['timeLabel'] as String?)?.trim().isNotEmpty == true ? map['timeLabel'] as String : '07:00 PM',
      enabled: map['enabled'] as bool? ?? true,
    );
  }

  FitnessReminder copyWith({String? label, String? timeLabel, bool? enabled}) {
    return FitnessReminder(
      label: label ?? this.label,
      timeLabel: timeLabel ?? this.timeLabel,
      enabled: enabled ?? this.enabled,
    );
  }
}

class FitnessAppStore {
  static const String _profileKey = 'fitness_profile';
  static const String _goalsKey = 'fitness_goals';
  static const String _remindersKey = 'fitness_reminders';

  static Future<FitnessProfile> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) {
      return FitnessProfile.defaults();
    }
    return FitnessProfile.fromMap(jsonDecode(raw) as Map<String, dynamic>);
  }

  static Future<void> saveProfile(FitnessProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toMap()));
  }

  static Future<FitnessGoals> loadGoals() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_goalsKey);
    if (raw == null || raw.isEmpty) {
      return FitnessGoals.defaults();
    }
    return FitnessGoals.fromMap(jsonDecode(raw) as Map<String, dynamic>);
  }

  static Future<void> saveGoals(FitnessGoals goals) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_goalsKey, jsonEncode(goals.toMap()));
  }

  static Future<List<FitnessReminder>> loadReminders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_remindersKey);
    if (raw == null || raw.isEmpty) {
      return const [
        FitnessReminder(label: 'Morning walk', timeLabel: '07:00 AM', enabled: true),
        FitnessReminder(label: 'Workout check-in', timeLabel: '07:00 PM', enabled: true),
        FitnessReminder(label: 'Hydration reminder', timeLabel: '10:30 PM', enabled: false),
      ];
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .cast<Map<String, dynamic>>()
        .map(FitnessReminder.fromMap)
        .toList();
  }

  static Future<void> saveReminders(List<FitnessReminder> reminders) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _remindersKey,
      jsonEncode(reminders.map((reminder) => reminder.toMap()).toList()),
    );
  }
}
