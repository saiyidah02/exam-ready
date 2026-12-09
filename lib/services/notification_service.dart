import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final NotificationService instance =
      NotificationService._();

  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();

    final timeZone =
        await FlutterTimezone.getLocalTimezone();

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
      android: AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      ),
    );

    await _plugin.initialize(settings: settings);

    _initialized = true;
  }

  Future<void> requestPermissions() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (android != null) {
      final allowed =
          await android.requestNotificationsPermission();

      if (allowed == false) {
        throw Exception('Notification permission denied');
      }
    }
  }

  static const NotificationDetails details =
      NotificationDetails(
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
  }) async {
    await initialize();
    await requestPermissions();

    if (!dateTime.isAfter(DateTime.now())) {
      throw Exception('Please select a future time');
    }

    final android = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    final exactAllowed =
        await android?.requestExactAlarmsPermission();

    await _plugin.zonedSchedule(
      id: id,
      title: language == 'ms'
           ? 'Masa untuk ulang kaji $subject!'
           : 'Time to revise $subject!',
      body: topic,
        payload: dateTime.toIso8601String(),
      scheduledDate: tz.TZDateTime.from(
        dateTime,
        tz.local,
      ),
      notificationDetails: details,
      androidScheduleMode: exactAllowed == false
          ? AndroidScheduleMode.inexactAllowWhileIdle
          : AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<List<PendingNotificationRequest>>
      getPendingReminders() async {
    await initialize();
    return _plugin.pendingNotificationRequests();
  }

  Future<void> cancelNotification(int id) async {
    await initialize();
    await _plugin.cancel(id: id);
  }
}