import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'dart:io';
import 'dart:math';

/// ──────────────────────────────────────────────────────
/// Notification ID Map (well-separated, no collisions):
///
///   100       – Nightly reminder (rituals/quests before midnight)
///   101       – Morning quest briefing
///   200       – Screen time limit trigger
///   201       – Low steps trigger (after 5 PM)
///   300–399   – Quest deadline reminders (per-quest, 6h)
/// ──────────────────────────────────────────────────────
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  final Random _random = Random();

  // ─── Notification Channel Details ──────────────────

  NotificationDetails _alertDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'aura_scan_alerts',
        'AuraScan Alerts',
        channelDescription: 'Trigger-based alerts for screen time, steps, and quest deadlines',
        icon: 'ic_stat_notify',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        styleInformation: BigTextStyleInformation(''),
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  NotificationDetails _reminderDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'aura_scan_reminders',
        'Daily Reminders',
        channelDescription: 'Scheduled daily reminders for rituals and quests',
        icon: 'ic_stat_notify',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );
  }

  // ─── Initialization ────────────────────────────────

  Future<void> init() async {
    tz_data.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('ic_stat_notify');

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // v21 uses all named parameters — settings:, not positional
    await _notifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (details) {
        // Handle notification tap if needed
      },
    );

    // Request permissions for Android 13+
    if (Platform.isAndroid) {
      await _notifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }
  }

  // ─── 1. Nightly Reminder (10 PM – 11:30 PM random) ─
  // Reminds user about incomplete rituals/quests before midnight.
  // Scheduled once per app session for today (or tomorrow if past window).

  Future<void> scheduleNightlyReminder({
    required int pendingQuestCount,
    required int pendingRitualCount,
  }) async {
    // Cancel any existing nightly reminder
    await _notifications.cancel(id: 100);

    // Nothing pending → no notification needed
    if (pendingQuestCount == 0 && pendingRitualCount == 0) return;

    // Pick a random minute between 22:00 and 23:30
    final randomMinute = _randomMinuteInWindow(
      startHour: 22, startMinute: 0,
      endHour: 23, endMinute: 30,
    );
    final hour = randomMinute ~/ 60;
    final minute = randomMinute % 60;

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local, now.year, now.month, now.day, hour, minute,
    );

    // If we're already past the window, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    // Build a contextual message
    final parts = <String>[];
    if (pendingQuestCount > 0) {
      parts.add('$pendingQuestCount quest${pendingQuestCount > 1 ? 's' : ''}');
    }
    if (pendingRitualCount > 0) {
      parts.add('$pendingRitualCount ritual${pendingRitualCount > 1 ? 's' : ''}');
    }
    final body = 'You still have ${parts.join(' and ')} pending. '
        'Complete them before the day resets at midnight.';

    await _notifications.zonedSchedule(
      id: 100,
      title: 'Day Ending Soon',
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: _reminderDetails(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  // ─── 2. Morning Quest Briefing (8 AM – 10 AM random) ─
  // Gentle reminder to add new quests or review yesterday's unfinished ones.

  Future<void> scheduleMorningBriefing({
    required int yesterdayIncompleteQuests,
  }) async {
    // Cancel any existing morning reminder
    await _notifications.cancel(id: 101);

    final randomMinute = _randomMinuteInWindow(
      startHour: 8, startMinute: 0,
      endHour: 10, endMinute: 0,
    );
    final hour = randomMinute ~/ 60;
    final minute = randomMinute % 60;

    final now = tz.TZDateTime.now(tz.local);
    // Schedule for tomorrow morning
    final tomorrow = now.add(const Duration(days: 1));
    final scheduledDate = tz.TZDateTime(
      tz.local, tomorrow.year, tomorrow.month, tomorrow.day, hour, minute,
    );

    final String title;
    final String body;

    if (yesterdayIncompleteQuests > 0) {
      title = 'Unfinished Business';
      body = 'You had $yesterdayIncompleteQuests incomplete quest'
          '${yesterdayIncompleteQuests > 1 ? 's' : ''} yesterday. '
          'Set new objectives or carry them forward.';
    } else {
      title = 'Good Morning, Commander';
      body = 'Plan today\'s quests early. A focused start leads to a '
          'stronger Aura Force by end of day.';
    }

    await _notifications.zonedSchedule(
      id: 101,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: _reminderDetails(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  // ─── 3. Screen Time Limit Trigger (immediate) ───────
  // Fires when user exceeds 4h screen time. Called by VitalityProvider.
  // Deduplication is handled by the caller using a per-day flag.

  Future<void> showScreenTimeLimitAlert({
    required double currentHours,
  }) async {
    await _notifications.show(
      id: 200,
      title: 'Screen Time Limit Hit',
      body: 'You crossed ${currentHours.toStringAsFixed(1)}h of screen usage today. '
          'Take a break to recover focus and protect your Aura Force.',
      notificationDetails: _alertDetails(),
    );
  }

  // ─── 4. Low Steps Trigger (immediate) ───────────────
  // Fires when time >= 5 PM and steps < weekly average.
  // Deduplication is handled by the caller using a per-day flag.

  Future<void> showLowStepsAlert({
    required int currentSteps,
    required int weeklyAverage,
  }) async {
    final diff = weeklyAverage - currentSteps;
    await _notifications.show(
      id: 201,
      title: 'Mobility Drop Detected',
      body: 'You are $diff steps below your weekly average. '
          'A short walk can help close the gap before the day ends.',
      notificationDetails: _alertDetails(),
    );
  }

  // ─── 5. Streak Shield Alert (immediate) ─────────────
  // Fires when one or more rituals have an active streak at risk today.

  Future<void> showStreakShieldAlert({
    required int atRiskCount,
  }) async {
    await _notifications.show(
      id: 202,
      title: 'Streak At Risk! 🔥',
      body: '$atRiskCount ritual${atRiskCount > 1 ? 's are' : ' is'} at risk of losing '
          '${atRiskCount > 1 ? 'their streaks' : 'its streak'}. '
          'Complete ${atRiskCount > 1 ? 'them' : 'it'} today to keep the fire alive.',
      notificationDetails: _alertDetails(),
    );
  }

  // ─── 6. Power Dip Alert (immediate) ─────────────────
  // Fires when steps are very low AND screen time is high simultaneously.

  Future<void> showPowerDipAlert({
    required int currentSteps,
    required double currentScreenHours,
  }) async {
    await _notifications.show(
      id: 203,
      title: 'Power Dip Detected ⚡',
      body: 'Only $currentSteps steps today with '
          '${currentScreenHours.toStringAsFixed(1)}h of screen time. '
          'Move more and reduce screen exposure to protect your Aura Force.',
      notificationDetails: _alertDetails(),
    );
  }

  // ─── 7. Quest Deadline Reminder (6h after creation) ─
  // Scheduled when a quest is created. Cancelled on completion/deletion.

  int _questNotificationId(String questId) =>
      300 + (questId.hashCode.abs() % 100);

  Future<void> scheduleQuestDeadlineReminder({
    required String questId,
    required String questTitle,
    required DateTime createdAt,
  }) async {
    final when = createdAt.add(const Duration(hours: 6));
    final now = DateTime.now();

    // Don't schedule if the 6h window has already passed
    if (!when.isAfter(now)) return;

    final scheduledDate = tz.TZDateTime.from(when, tz.local);
    final id = _questNotificationId(questId);

    await _notifications.zonedSchedule(
      id: id,
      title: 'Quest Still Pending',
      body: '"$questTitle" has been open for 6 hours. '
          'Complete it before the cycle ends to secure your XP.',
      scheduledDate: scheduledDate,
      notificationDetails: _alertDetails(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: 'quest:$questId',
    );
  }

  Future<void> cancelQuestDeadlineReminder(String questId) async {
    await _notifications.cancel(id: _questNotificationId(questId));
  }

  // ─── Utility ───────────────────────────────────────

  Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }

  int _randomMinuteInWindow({
    required int startHour,
    required int startMinute,
    required int endHour,
    required int endMinute,
  }) {
    final startTotal = startHour * 60 + startMinute;
    final endTotal = endHour * 60 + endMinute;
    final span = (endTotal - startTotal).clamp(0, 24 * 60);
    final offset = span == 0 ? 0 : _random.nextInt(span + 1);
    return startTotal + offset;
  }
}
