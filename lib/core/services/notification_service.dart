import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'package:akenpro_cards/core/constants/app_constants.dart';
import 'package:akenpro_cards/core/models/schedule_model.dart';
import 'package:akenpro_cards/core/repositories/affirmation_repository.dart';
import 'package:akenpro_cards/core/repositories/goal_repository.dart';
import 'package:akenpro_cards/core/repositories/schedule_repository.dart';
import 'package:akenpro_cards/core/services/locale_service.dart';
import 'package:akenpro_cards/core/services/notification_messages.dart';
import 'package:akenpro_cards/core/services/smart_reminder_service.dart';
import 'package:akenpro_cards/l10n/generated/app_localizations.dart';

class NotificationService {
  NotificationService(
    this._scheduleRepo,
    this._affirmationRepo,
    this._goalRepo,
    this._smartReminder,
    this._localeService,
  );

  final ScheduleRepository _scheduleRepo;
  final AffirmationRepository _affirmationRepo;
  final GoalRepository _goalRepo;
  final SmartReminderService _smartReminder;
  final LocaleService _localeService;

  final _plugin = FlutterLocalNotificationsPlugin();
  final _random = Random();
  bool _initialized = false;

  static const snoozeNotificationId = 8888;
  static const prosperityNotificationId = 9999;
  static const miracleBaseId = 7000;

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

      await _createChannels();
      _initialized = true;
      await scheduleAllReminders();
    } catch (e, st) {
      debugPrint('Notification init failed: $e\n$st');
      _initialized = true;
    }
  }

  void Function(NotificationResponse)? onNotificationTap;

  void _onNotificationTap(NotificationResponse response) {
    onNotificationTap?.call(response);
  }

  Future<void> _createChannels() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;

    final prefs = await SharedPreferences.getInstance();
    final vibrationKey = prefs.getString(AppConstants.vibrationPatternKey) ?? 'medium';
    final pattern = NotificationMessages.vibrationPatternFor(vibrationKey);

    await android.createNotificationChannel(
      AndroidNotificationChannel(
        AppConstants.priorityChannelId,
        'AkenPro Priority',
        description: 'High priority personal reminders',
        importance: Importance.max,
        playSound: true,
        sound: const RawResourceAndroidNotificationSound('goal_card_alert'),
        enableVibration: true,
        vibrationPattern: Int64List.fromList(pattern),
        showBadge: true,
      ),
    );

    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        AppConstants.goalChannelId,
        'Goal Reminders',
        description: 'Goal Card reminders',
        importance: Importance.high,
      ),
    );

    await android.createNotificationChannel(
      AndroidNotificationChannel(
        AppConstants.prosperityChannelId,
        'Prosperity Mode',
        description: 'Automatic affirmations',
        importance: Importance.defaultImportance,
        sound: const RawResourceAndroidNotificationSound('prosperity_alert'),
      ),
    );

    await android.createNotificationChannel(
      AndroidNotificationChannel(
        AppConstants.miracleChannelId,
        'Miracle Mode',
        description: 'Hope & miracle affirmations',
        importance: Importance.high,
        sound: const RawResourceAndroidNotificationSound('miracle_alert'),
      ),
    );
  }

  Future<AppLocalizations> _l10n() async {
    final locale = await _localeService.resolveLocale();
    return lookupAppLocalizations(locale);
  }

  Future<AndroidNotificationDetails> _priorityDetails({
    String sound = 'goal_card_alert',
    bool fullScreen = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final vibrationKey = prefs.getString(AppConstants.vibrationPatternKey) ?? 'medium';
    final pattern = NotificationMessages.vibrationPatternFor(vibrationKey);

    return AndroidNotificationDetails(
      AppConstants.priorityChannelId,
      'AkenPro Priority',
      channelDescription: 'High priority personal reminders',
      importance: Importance.max,
      priority: Priority.max,
      visibility: NotificationVisibility.public,
      category: AndroidNotificationCategory.message,
      styleInformation: const BigTextStyleInformation(''),
      fullScreenIntent: fullScreen,
      sound: RawResourceAndroidNotificationSound(sound),
      enableVibration: true,
      vibrationPattern: Int64List.fromList(pattern),
      ticker: 'AkenPro Cards',
    );
  }

  Future<void> scheduleAllReminders() async {
    try {
      await _plugin.cancelAll();
      final prefs = await SharedPreferences.getInstance();
      final smartEnabled = prefs.getBool(AppConstants.smartReminderKey) ?? false;
      final focusMode = prefs.getBool(AppConstants.focusModeKey) ?? false;

      List<ScheduleModel> schedules;
      if (smartEnabled) {
        final times = await _smartReminder.getBestReminderTimes();
        schedules = times.asMap().entries.map((e) {
          return ScheduleModel(
            id: e.key + 1,
            reminderTime: e.value,
            enabled: true,
            createdAt: DateTime.now(),
          );
        }).toList();
      } else {
        schedules = await _scheduleRepo.getAll();
      }

      for (final schedule in schedules.where((s) => s.enabled)) {
        await _scheduleDailyReminder(schedule, fullScreen: focusMode);
      }
      await _scheduleProsperityModeIfEnabled();
      await _scheduleMiracleModeIfEnabled();
    } catch (e, st) {
      debugPrint('Schedule reminders failed: $e\n$st');
    }
  }

  SmartReminderService get smartReminder => _smartReminder;

  Future<void> _scheduleDailyReminder(
    ScheduleModel schedule, {
    bool fullScreen = false,
  }) async {
    try {
      final parts = schedule.reminderTime.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      final now = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      final l10n = await _l10n();
      final userName = await _localeService.getUserName();
      final body = NotificationMessages.randomGoalMessage(l10n, userName);
      final details = await _priorityDetails(fullScreen: fullScreen);

      await _plugin.zonedSchedule(
        schedule.id,
        l10n.notifTitle,
        body,
        scheduled,
        NotificationDetails(android: details),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'goal_card',
      );
    } catch (e, st) {
      debugPrint('Schedule reminder ${schedule.reminderTime} failed: $e\n$st');
    }
  }

  Future<void> snooze10Minutes() async {
    final l10n = await _l10n();
    final userName = await _localeService.getUserName();
    final scheduled = tz.TZDateTime.now(tz.local).add(const Duration(minutes: 10));
    final details = await _priorityDetails(fullScreen: true);

    await _plugin.zonedSchedule(
      snoozeNotificationId,
      l10n.notifTitle,
      NotificationMessages.randomGoalMessage(l10n, userName),
      scheduled,
      NotificationDetails(android: details),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: 'fullscreen_reminder',
    );
  }

  Future<void> _scheduleProsperityModeIfEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final enabled = prefs.getBool(AppConstants.prosperityModeKey) ?? false;
      if (!enabled) return;

      final locale = await _localeService.resolveLocale();
      final affirmation = await _affirmationRepo.getRandom(category: 'PROSPERITY');
      final body = affirmation?.contentFor(locale) ??
          (locale.languageCode == 'en'
              ? 'I am a magnet for prosperity.'
              : 'Saya adalah magnet bagi kemakmuran.');
      final l10n = await _l10n();

      await _plugin.periodicallyShow(
        prosperityNotificationId,
        l10n.prosperityMode,
        body,
        RepeatInterval.everyMinute,
        NotificationDetails(
          android: AndroidNotificationDetails(
            AppConstants.prosperityChannelId,
            'Prosperity Mode',
            channelDescription: 'Automatic affirmations',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            sound: const RawResourceAndroidNotificationSound('prosperity_alert'),
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'affirmation',
      );
    } catch (e, st) {
      debugPrint('Prosperity mode schedule failed: $e\n$st');
    }
  }

  Future<void> _scheduleMiracleModeIfEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final enabled = prefs.getBool(AppConstants.miracleModeKey) ?? false;
      if (!enabled) return;

      final frequency = prefs.getInt(AppConstants.miracleFrequencyKey) ?? 3;
      final locale = await _localeService.resolveLocale();
      final l10n = await _l10n();
      final now = tz.TZDateTime.now(tz.local);
      final startHour = 8;
      final endHour = 21;
      final span = endHour - startHour;
      final interval = span / frequency;

      for (var i = 0; i < frequency; i++) {
        final hour = startHour + (interval * i).round();
        var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, _random.nextInt(30));
        if (scheduled.isBefore(now)) {
          scheduled = scheduled.add(const Duration(days: 1));
        }

        String body;
        final type = _random.nextInt(3);
        if (type == 0) {
          final card = await _affirmationRepo.getRandom(category: 'MIRACLE');
          body = card?.contentFor(locale) ?? l10n.notifMiracleHope;
        } else if (type == 1) {
          body = l10n.notifMiracleHope;
        } else {
          final goal = await _goalRepo.getFavorite();
          body = goal?.content ?? l10n.notifGoalCard;
        }

        await _plugin.zonedSchedule(
          miracleBaseId + i,
          l10n.notifTitle,
          body,
          scheduled,
          NotificationDetails(
            android: AndroidNotificationDetails(
              AppConstants.miracleChannelId,
              'Miracle Mode',
              channelDescription: 'Hope & miracle affirmations',
              importance: Importance.high,
              priority: Priority.high,
              sound: const RawResourceAndroidNotificationSound('miracle_alert'),
              category: AndroidNotificationCategory.message,
              styleInformation: BigTextStyleInformation(body),
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
          payload: 'miracle',
        );
      }
    } catch (e, st) {
      debugPrint('Miracle mode schedule failed: $e\n$st');
    }
  }

  Future<void> setProsperityMode(bool enabled, {int intervalMinutes = 30}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prosperityModeKey, enabled);
    await prefs.setInt(AppConstants.prosperityIntervalKey, intervalMinutes);
    await scheduleAllReminders();
  }

  Future<void> setMiracleMode(bool enabled, {int frequency = 3}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.miracleModeKey, enabled);
    await prefs.setInt(AppConstants.miracleFrequencyKey, frequency);
    await scheduleAllReminders();
  }

  Future<void> onLocaleChanged() async {
    await scheduleAllReminders();
  }
}
