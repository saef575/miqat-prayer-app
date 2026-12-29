import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/prayer_models.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const String _adhanChannelId = 'miqat_adhan_channel';
  static const String _preAdhanChannelId = 'miqat_pre_adhan_channel';

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;

    tz_data.initializeTimeZones();
    _configureLocalTimezone();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(initSettings);
    await requestPermissions();
    _initialized = true;
  }

  void _configureLocalTimezone() {
    try {
      final localOffset = DateTime.now().timeZoneOffset;
      final locations = tz.timeZoneDatabase.locations;
      for (final entry in locations.entries) {
        final loc = entry.value;
        final currentOffset = Duration(
          milliseconds: loc.currentTimeZone.offset,
        );
        if (currentOffset == localOffset) {
          tz.setLocalLocation(loc);
          return;
        }
      }
      // Fallback to Asia/Riyadh (+03:00) if no exact match
      tz.setLocalLocation(tz.getLocation('Asia/Riyadh'));
    } catch (_) {
      // Keep default tz.local if lookup fails
    }
  }

  Future<void> requestPermissions() async {
    if (kIsWeb) return;

    final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    await iosPlugin?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
  }

  /// Schedules both at-adhan notifications and pre-adhan reminders (e.g. 5 min before)
  /// for today and tomorrow across all enabled prayers.
  Future<int> schedulePrayerNotifications({
    required DailyPrayerTimes today,
    required DailyPrayerTimes tomorrow,
    required CityLocation location,
    required bool adhanEnabled,
    required bool preAdhanEnabled,
    required int preAdhanMinutes,
    required Map<PrayerType, bool> prayerToggles,
  }) async {
    if (kIsWeb) return 0;
    if (!_initialized) await initialize();

    await _plugin.cancelAll();

    if (!adhanEnabled && !preAdhanEnabled) return 0;

    final now = DateTime.now();
    var scheduledCount = 0;
    final days = [today, tomorrow];

    for (var dayIndex = 0; dayIndex < days.length; dayIndex++) {
      final dayTimes = days[dayIndex];
      for (final entry in dayTimes.entries) {
        final prayer = entry.key;
        final prayerTime = entry.value;
        if (!(prayerToggles[prayer] ?? prayer.isObligatory)) continue;

        final baseId = (dayIndex + 1) * 100 + prayer.index * 10;

        // 1) Pre-Adhan Reminder (default: 5 minutes before)
        if (preAdhanEnabled && preAdhanMinutes > 0) {
          final reminderTime = prayerTime.subtract(
            Duration(minutes: preAdhanMinutes),
          );
          if (reminderTime.isAfter(now)) {
            await _scheduleSingle(
              id: baseId + 1,
              title: 'اقترب وقت صلاة ${prayer.arabicName}',
              body:
                  'متبقي $preAdhanMinutes دقائق على أذان ${prayer.arabicName} في ${location.name}',
              scheduledTime: reminderTime,
              channelId: _preAdhanChannelId,
              channelName: 'تنبيه قبل الأذان',
              channelDescription: 'تنبيه قبل دخول وقت الصلاة بدقائق معدودة',
            );
            scheduledCount++;
          }
        }

        // 2) At-Adhan Notification
        if (adhanEnabled && prayerTime.isAfter(now)) {
          final title = prayer == PrayerType.sunrise
              ? 'حان وقت شروق الشمس'
              : 'حان الآن موعد أذان ${prayer.arabicName}';
          final body = prayer == PrayerType.sunrise
              ? 'أشرقت الشمس في ${location.name}'
              : 'حيّ على الصلاة — دخل وقت صلاة ${prayer.arabicName} في ${location.name}';

          await _scheduleSingle(
            id: baseId + 2,
            title: title,
            body: body,
            scheduledTime: prayerTime,
            channelId: _adhanChannelId,
            channelName: 'تنبيهات الأذان',
            channelDescription: 'إشعارات دخول أوقات الصلوات الخمس',
          );
          scheduledCount++;
        }
      }
    }

    return scheduledCount;
  }

  Future<void> _scheduleSingle({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    required String channelId,
    required String channelName,
    required String channelDescription,
  }) async {
    final tzTime = tz.TZDateTime.from(scheduledTime, tz.local);

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tzTime,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<bool> sendTestNotification({required int preAdhanMinutes}) async {
    if (kIsWeb) return false;
    if (!_initialized) await initialize();

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _preAdhanChannelId,
        'تنبيه قبل الأذان',
        channelDescription: 'إشعار تجريبي لتطبيق ميقات',
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _plugin.show(
      9999,
      'تنبيه تجريبي — تطبيق ميقات',
      'التنبيهات تعمل بنجاح! سيتم تنبيهك قبل الأذان بـ $preAdhanMinutes دقائق وعند دخول الوقت.',
      details,
    );
    return true;
  }
}
