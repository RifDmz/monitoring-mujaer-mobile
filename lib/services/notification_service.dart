import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/water_data.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    const initSettings = InitializationSettings(
      android: androidSettings,
    );

    await _plugin.initialize(initSettings);

    final androidPlugin =
    _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.requestNotificationsPermission();
  }

  static Future<void> showKurasAlert(WaterData data) async {
    const androidDetails = AndroidNotificationDetails(
      'peringatan_air_channel',
      'Peringatan Kualitas Air',
      channelDescription: 'Notifikasi ketika air harus dikuras',
      importance: Importance.max,
      priority: Priority.high,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await _plugin.show(
      data.ts,
      'Air Harus Dikuras',
      'Kondisi air terdeteksi melewati batas normal. Segera lakukan pengecekan dan pengurasan air.',
      notificationDetails,
    );
  }
}