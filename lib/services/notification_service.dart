import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._();

  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();

    final timeZone = await FlutterTimezone.getLocalTimezone();

    final timezoneId = timeZone.identifier == 'GMT'
        ? 'Etc/GMT'
        : timeZone.identifier;

    try {
      tz.setLocalLocation(tz.getLocation(timezoneId));
    } on tz.LocationNotFoundException {
      // GMT may be missing from the bundled database; UTC has the same offset.
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );

    await _plugin.initialize(settings: settings);

    _initialized = true;
  }

  Future<void> requestPermissions() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (android != null) {
      final allowed = await android.requestNotificationsPermission();

      if (allowed == false) {
        throw Exception('Notification permission denied');
      }
    }
  }

  static const NotificationDetails details = NotificationDetails(
    android: AndroidNotificationDetails(
      'study_reminders',
      'Study Reminders',
      channelDescription: 'Examination revision reminders',
      importance: Importance.max,
      priority: Priority.high,
    ),
  );

  Future<void> showTestNotification() async {
    await initialize();
    await requestPermissions();

    await _plugin.show(
      id: 0,
      title: 'ExamReady',
      body: 'Your study reminder is working!',
      notificationDetails: details,
    );
  }

  Future<void> scheduleNotification({
    required int id,
    required String subject,
    required String topic,
    required DateTime dateTime,
    String language = 'en',
    PendingNotificationRequest? previous,
    int? examId,
    int? topicId,
  }) async {
    await initialize();
    await requestPermissions();

    if (!dateTime.isAfter(DateTime.now())) {
      throw Exception('Please select a future time');
    }

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    final exactAllowed = await android?.requestExactAlarmsPermission();

    final mode = exactAllowed == false
        ? AndroidScheduleMode.inexactAllowWhileIdle
        : AndroidScheduleMode.exactAllowWhileIdle;
    if (!dateTime.isAfter(DateTime.now())) {
      throw Exception('Please select a future time');
    }
    if (previous != null) {
      final pending = await getPendingReminders();
      if (previous.id != id || !pending.any((item) => item.id == id)) {
        throw Exception('Original reminder is no longer pending');
      }
    }
    try {
      // Android replaces the pending alarm when the same ID is scheduled.
      // Do not cancel first: permission or validation failures must not erase it.
      await _scheduleRaw(
        id: id,
        title: language == 'ms'
            ? 'Masa untuk ulang kaji $subject!'
            : 'Time to revise $subject!',
        body: topic,
        dateTime: dateTime,
        payload: jsonEncode({
          'date': dateTime.toIso8601String(),
          'examId': examId,
          'topicId': topicId,
        }),
        mode: mode,
      );
    } catch (error) {
      if (previous != null) {
        final oldDate = reminderDate(previous.payload);
        if (oldDate == null || !oldDate.isAfter(DateTime.now())) {
          throw Exception(
            'Update failed; original time is no longer valid: $error',
          );
        }
        try {
          await _scheduleRaw(
            id: previous.id,
            title: previous.title ?? 'ExamReady',
            body: previous.body ?? '',
            dateTime: oldDate,
            payload: previous.payload!,
            mode: mode,
          );
        } catch (restoreError) {
          throw Exception(
            'Update and recovery failed. Check reminders: $restoreError',
          );
        }
        throw Exception('Update failed; original reminder restored: $error');
      }
      rethrow;
    }
  }

  Future<void> _scheduleRaw({
    required int id,
    required String title,
    required String body,
    required DateTime dateTime,
    required String payload,
    required AndroidScheduleMode mode,
  }) async {
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      payload: payload,
      scheduledDate: tz.TZDateTime.from(dateTime, tz.local),
      notificationDetails: details,
      androidScheduleMode: mode,
    );
  }

  Future<List<PendingNotificationRequest>> getPendingReminders() async {
    await initialize();
    return _plugin.pendingNotificationRequests();
  }

  // Older reminders contain only an ISO date; keep them readable.
  static Map<String, dynamic> reminderMetadata(String? payload) {
    try {
      final decoded = jsonDecode(payload ?? '');
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // Legacy ISO date payload.
    }
    return {};
  }

  static DateTime? reminderDate(String? payload) {
    final date = reminderMetadata(payload)['date'];
    return DateTime.tryParse(date is String ? date : payload ?? '');
  }

  Future<void> restoreReminder(PendingNotificationRequest reminder) async {
    final date = reminderDate(reminder.payload);
    if (date == null || !date.isAfter(DateTime.now())) return;
    await initialize();
    await _scheduleRaw(
      id: reminder.id,
      title: reminder.title ?? 'ExamReady',
      body: reminder.body ?? '',
      dateTime: date,
      payload: reminder.payload ?? date.toIso8601String(),
      mode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancelNotification(int id) async {
    await initialize();
    await _plugin.cancel(id: id);
  }
}
