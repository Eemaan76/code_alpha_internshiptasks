import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../data/fitness_profile_store.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );
    _initialized = true;
  }

  Future<void> scheduleReminders() async {
    final reminders = await FitnessAppStore.loadReminders();
    for (final reminder in reminders) {
      if (!reminder.enabled) continue;
      final parts = reminder.timeLabel.split(' ');
      if (parts.length < 2) continue;
      final timeParts = parts[0].split(':');
      if (timeParts.length < 2) continue;
      int hour = int.parse(timeParts[0]);
      final int _minute = int.parse(timeParts[1]);
      if (parts[1] == 'PM' && hour != 12) hour += 12;
      if (parts[1] == 'AM' && hour == 12) hour = 0;

      await _plugin.periodicallyShow(
        reminder.label.hashCode,
        reminder.label,
        'Time to ${reminder.label.toLowerCase()}!',
        RepeatInterval.daily,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'fitness_reminders',
            'Fitness Reminders',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  Future<void> showCheckIn() async {
    await _plugin.show(
      999,
      'Daily check-in',
      'Log today\'s activity and keep your streak alive!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'fitness_checkin',
          'Daily Check-in',
          importance: Importance.defaultImportance,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}
