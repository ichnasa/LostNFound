import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'lostnfound_matches';
  static const String _channelName = 'Kecocokan Barang';
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    _initialized = true;
  }

  void _onNotificationTap(NotificationResponse response) {
    if (response.payload == 'matches' && Get.currentRoute != AppRoutes.home) {
      Get.toNamed(AppRoutes.home);
    }
  }

  Future<void> showMatchNotification({required int newMatches}) async {
    if (newMatches <= 0) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: 'Pemberitahuan saat ditemukan kandidat barang yang cocok.',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.show(
      id: 1001,
      title: 'Ada kemungkinan barang cocok',
      body: newMatches == 1
          ? 'Satu laporan baru cocok dengan barang yang Anda cari.'
          : 'Ada $newMatches laporan baru yang mungkin cocok dengan barang Anda.',
      notificationDetails: details,
      payload: 'matches',
    );
  }
}
