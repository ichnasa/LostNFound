import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../config/env.dart';

/// Menjadwalkan pemeriksaan kandidat kecocokan secara berkala di Android.
///
/// AuthController perlu menyimpan token sesi menggunakan key
/// [authTokenPreferenceKey] agar worker dapat mengakses endpoint terproteksi.
class BackgroundService {
  BackgroundService._();

  static final BackgroundService instance = BackgroundService._();

  static const String authTokenPreferenceKey = 'auth_token';
  static const String _taskName = 'lostnfound_check_matches';
  static const String _uniqueTaskName = 'lostnfound_periodic_match_check';
  static const String _notifiedKeysPreference = 'notified_match_keys';
  bool _scheduled = false;

  Future<void> initializeAndSchedule({String? token}) async {
    if (kIsWeb) return;

    final preferences = await SharedPreferences.getInstance();
    final normalizedToken = token?.trim() ?? '';
    if (normalizedToken.isEmpty) {
      await preferences.remove(authTokenPreferenceKey);
      try {
        await Workmanager().cancelByUniqueName(_uniqueTaskName);
      } catch (_) {
        // Belum ada pekerjaan terjadwal; tidak perlu menghentikan aplikasi.
      }
      _scheduled = false;
      return;
    }
    await preferences.setString(authTokenPreferenceKey, normalizedToken);

    if (_scheduled) return;

    await Workmanager().initialize(
      lostNFoundCallbackDispatcher,
      isInDebugMode: kDebugMode,
    );

    await Workmanager().registerPeriodicTask(
      _uniqueTaskName,
      _taskName,
      frequency: const Duration(hours: 12),
      initialDelay: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
      inputData: {'baseUrl': Env.baseUrl},
    );
    _scheduled = true;
  }

  Future<void> cancelAndClearSession() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(authTokenPreferenceKey);
    if (!kIsWeb) {
      await Workmanager().cancelByUniqueName(_uniqueTaskName);
    }
    _scheduled = false;
  }
}

@pragma('vm:entry-point')
void lostNFoundCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != BackgroundService._taskName) return true;

    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();

    try {
      final preferences = await SharedPreferences.getInstance();
      final token = preferences.getString(
        BackgroundService.authTokenPreferenceKey,
      );
      if (token == null || token.trim().isEmpty) {
        // Worker belum dapat berjalan sampai pengguna memiliki sesi login.
        return true;
      }

      final baseUrl = inputData?['baseUrl']?.toString();
      final dio = Dio(
        BaseOptions(
          baseUrl: (baseUrl == null || baseUrl.isEmpty) ? Env.baseUrl : baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 15),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      final response = await dio.get('/matches/check');
      final body = response.data;
      if (body is! Map || body['success'] != true || body['data'] is! List) {
        return false;
      }

      final data = body['data'] as List;
      final previouslyNotified =
          preferences
              .getStringList(BackgroundService._notifiedKeysPreference)
              ?.toSet() ??
          <String>{};
      final currentKeys = <String>[];

      for (final reportGroup in data) {
        if (reportGroup is! Map) continue;
        final lostReport = reportGroup['lost_report'];
        final matches = reportGroup['matches'];
        if (lostReport is! Map || matches is! List) continue;

        final lostId = lostReport['id']?.toString() ?? '';
        for (final match in matches) {
          if (match is! Map) continue;
          final matchId = match['id']?.toString() ?? '';
          if (lostId.isEmpty || matchId.isEmpty) continue;
          currentKeys.add('$lostId:$matchId');
        }
      }

      final newMatches = currentKeys
          .where((key) => !previouslyNotified.contains(key))
          .toList();

      if (newMatches.isNotEmpty) {
        final plugin = FlutterLocalNotificationsPlugin();
        await plugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('@mipmap/ic_launcher'),
            iOS: DarwinInitializationSettings(),
          ),
        );
        const details = NotificationDetails(
          android: AndroidNotificationDetails(
            'lostnfound_matches',
            'Kecocokan Barang',
            channelDescription: 'Pemberitahuan kandidat barang yang cocok.',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        );
        await plugin.show(
          id: 1002,
          title: 'Ada kemungkinan barang cocok',
          body: newMatches.length == 1
              ? 'Satu laporan baru cocok dengan barang yang Anda cari.'
              : 'Ada ${newMatches.length} kandidat kecocokan baru.',
          notificationDetails: details,
          payload: 'matches',
        );
      }

      // Batasi riwayat agar preferences tidak tumbuh tanpa batas.
      final mergedKeys = <String>{
        ...previouslyNotified,
        ...currentKeys,
      }.toList();
      final retainedKeys = mergedKeys.length > 300
          ? mergedKeys.sublist(mergedKeys.length - 300)
          : mergedKeys;
      await preferences.setStringList(
        BackgroundService._notifiedKeysPreference,
        retainedKeys,
      );
      return true;
    } catch (error) {
      debugPrint('Background match check gagal: $error');
      return false;
    }
  });
}
