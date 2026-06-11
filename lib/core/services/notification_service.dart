import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/models/schedule_model.dart';
import 'package:akenpro_cards/core/repositories/affirmation_repository.dart';
import 'package:akenpro_cards/core/repositories/schedule_repository.dart';

class NotificationService {
  NotificationService(this._scheduleRepo, this._affirmationRepo);

  final ScheduleRepository _scheduleRepo;
  final AffirmationRepository _affirmationRepo;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const goalChannelId = 'goal_reminders';
  static const prosperityChannelId = 'prosperity_mode';

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const settings = InitializationSettings(android: android);
      await _plugin.initialize(
        settings,
        onDidReceiveNotificationResponse: _onNotificationTap,
      );

      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      _initialized = true;
      await scheduleAllReminders();
    } catch (e, st) {
      debugPrint('Notification init failed: $e\n$st');
      _initialized = true;
    }
  }

  void _onNotificationTap(NotificationResponse response) {}

  Future<void> scheduleAllReminders() async {
    try {
      await _plugin.cancelAll();
      final schedules = await _scheduleRepo.getAll();
      for (final schedule in schedules.where((s) => s.enabled)) {
        await _scheduleDailyReminder(schedule);
      }
      await _scheduleProsperityModeIfEnabled();
    } catch (e, st) {
      debugPrint('Schedule reminders failed: $e\n$st');
    }
  }

  Future<void> _scheduleDailyReminder(ScheduleModel schedule) async {
    try {
      final parts = schedule.reminderTime.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      await _plugin.zonedSchedule(
        schedule.id,
        'AkenPro Cards',
        'Waktunya membaca Goal Card Anda.',
        scheduled,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            goalChannelId,
            'Goal Reminders',
            channelDescription: 'Pengingat membaca Goal Card',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'goal_card',
      );
    } catch (e, st) {
      debugPrint('Schedule reminder ${schedule.reminderTime} failed: $e\n$st');
    }
  }

  Future<void> _scheduleProsperityModeIfEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final enabled = prefs.getBool(AppConstants.prosperityModeKey) ?? false;
      if (!enabled) {
        await _plugin.cancel(9999);
        return;
      }
      final affirmation = await _affirmationRepo.getRandom();
      final body = affirmation?.content ?? 'Saya adalah magnet bagi kemakmuran.';

      await _plugin.periodicallyShow(
        9999,
        'Prosperity Mode',
        body,
        RepeatInterval.everyMinute,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            prosperityChannelId,
            'Prosperity Mode',
            channelDescription: 'Afirmasi otomatis',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'affirmation',
      );
    } catch (e, st) {
      debugPrint('Prosperity mode schedule failed: $e\n$st');
    }
  }

  Future<void> setProsperityMode(bool enabled, {int intervalMinutes = 30}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prosperityModeKey, enabled);
    await prefs.setInt(AppConstants.prosperityIntervalKey, intervalMinutes);
    await _scheduleProsperityModeIfEnabled();
  }
}
