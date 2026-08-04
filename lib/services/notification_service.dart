import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Handles a background FCM message (app killed / in background).
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await NotificationService().initForBackground();
  final n = message.notification;
  if (n != null) {
    await NotificationService().showLocal(
      n.title ?? 'Reading Club',
      n.body ?? '',
      route: message.data['route']?.toString(),
    );
  }
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  int _autoId = 10000;

  static const _meetingsChannel = AndroidNotificationChannel(
    'meetings',
    'Club Meetings',
    description: 'Meeting reminders and announcements',
    importance: Importance.high,
  );
  static const _questionsChannel = AndroidNotificationChannel(
    'questions',
    'Discussion Questions',
    description: 'New questions added by members',
    importance: Importance.high,
  );
  static const _chaptersChannel = AndroidNotificationChannel(
    'chapters',
    'Chapter Updates',
    description: 'When a chapter unlocks for you',
    importance: Importance.high,
  );

  /// Set by the app to navigate when a notification is tapped.
  void Function(String? payload)? onNotificationTap;

  /// Set by the app to show an in-app banner while the app is open.
  void Function(String title, String body, {String? route})? onInAppBanner;

  int _nextId() => _autoId++;

  /// Initializes the plugin only (used in the background FCM isolate).
  Future<void> initForBackground() async {
    await _initPlugin();
  }

  Future<void> _initPlugin() async {
    tz.initializeTimeZones();
    try {
      final tzName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzName));
    } catch (_) {
      try {
        tz.setLocalLocation(tz.getLocation(DateTime.now().timeZoneName));
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('UTC'));
      }
    }

    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (response) {
        onNotificationTap?.call(response.payload);
      },
    );

    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(_meetingsChannel);
    await android?.createNotificationChannel(_questionsChannel);
    await android?.createNotificationChannel(_chaptersChannel);
  }

  /// Sets up permissions, FCM token registration and message handlers.
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    await _initPlugin();

    // Android 13+ runtime permission
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    // iOS permission
    await FirebaseMessaging.instance.requestPermission();

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await _registerToken(user.uid);
    }

    FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) _saveToken(uid, token);
    });

    // Show FCM notifications while the app is in the foreground.
    FirebaseMessaging.onMessage.listen((message) {
      final n = message.notification;
      if (n != null) {
        showLocal(n.title ?? 'Reading Club', n.body ?? '', route: message.data['route']?.toString());
      }
    });
  }

  Future<void> _registerToken(String uid) async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) await _saveToken(uid, token);
    } catch (e) {
      debugPrint('FCM token registration failed: $e');
    }
  }

  Future<void> _saveToken(String uid, String token) async {
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'fcmTokens': FieldValue.arrayUnion([token]),
    }, SetOptions(merge: true));
  }

  NotificationDetails _details(AndroidNotificationChannel channel) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        importance: channel.importance,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }

  /// Shows an immediate local notification.
  Future<void> showLocal(String title, String body, {String? route}) async {
    final channel = _channelFor(route);
    await _plugin.show(_nextId(), title, body, _details(channel), payload: route);
    _showInApp(title, body, route: route);
  }

  void _showInApp(String title, String body, {String? route}) {
    try {
      onInAppBanner?.call(title, body, route: route);
    } catch (_) {
      // Banner UI is best-effort; never break notification delivery.
    }
  }

  AndroidNotificationChannel _channelFor(String? route) {
    if (route == 'meetings') return _meetingsChannel;
    if (route != null && route.startsWith('chapter:')) return _chaptersChannel;
    return _questionsChannel;
  }

  Future<void> showQuestion(String author) async {
    await showLocal('💬 New discussion question', '$author asked something for the club', route: 'meetings');
  }

  Future<void> showMeetingScheduled(String title, String schedule) async {
    await showLocal('📅 New meeting scheduled', '$title · $schedule', route: 'meetings');
  }

  Future<void> showChapterUnlocked(int chapterNum, String chapterTitle) async {
    await showLocal('📖 Chapter $chapterNum unlocked', '$chapterTitle is ready for you', route: 'chapter:$chapterNum');
  }

  static const int _meetingReminderId = 1001;

  /// Schedules a reminder 30 minutes before the meeting starts.
  Future<void> scheduleMeetingReminder(DateTime meetingTime, String title) async {
    await cancelMeetingReminder();
    final reminderAt = meetingTime.subtract(const Duration(minutes: 30));
    if (!reminderAt.isAfter(DateTime.now())) return;

    await _plugin.zonedSchedule(
      _meetingReminderId,
      'Meeting in 30 minutes',
      '$title starts soon — don\'t forget to join!',
      tz.TZDateTime.from(reminderAt, tz.local),
      _details(_meetingsChannel),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancelMeetingReminder() async {
    await _plugin.cancel(_meetingReminderId);
  }

  /// Schedules an unlock reminder for a future chapter (its opening Saturday).
  Future<void> scheduleChapterUnlock(int chapterNum, DateTime unlockDate, String chapterTitle) async {
    final id = 2000 + chapterNum;
    await _plugin.cancel(id);
    final at = tz.TZDateTime.from(unlockDate, tz.local);
    if (!at.isAfter(tz.TZDateTime.now(tz.local))) return;

    await _plugin.zonedSchedule(
      id,
      '📖 Chapter $chapterNum unlocks today',
      'Your next chapter, "$chapterTitle", is ready to start.',
      at,
      _details(_chaptersChannel),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancelChapterUnlock(int chapterNum) async {
    await _plugin.cancel(2000 + chapterNum);
  }
}
