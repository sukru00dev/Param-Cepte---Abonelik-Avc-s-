import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as fln;
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/subscription_model.dart';
import '../navigator_key.dart';
import '../viewmodels/subscription_viewmodel.dart';
import '../screens/subscription_detail_screen.dart';

class NotificationService {
  static final fln.FlutterLocalNotificationsPlugin _notifications =
      fln.FlutterLocalNotificationsPlugin();

  /// Bildirimleri başlat
  static Future<void> init() async {
    // Timezone veritabanını başlat
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));

    const initializationSettingsAndroid = fln.AndroidInitializationSettings(
      '@mipmap/launcher_icon',
    );

    const initializationSettings = fln.InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  /// İzinleri iste (Android 12+ için)
  static Future<void> requestPermissions() async {
    final fln.AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notifications
            .resolvePlatformSpecificImplementation<
              fln.AndroidFlutterLocalNotificationsPlugin
            >();

    await androidImplementation?.requestExactAlarmsPermission();
    await androidImplementation?.requestNotificationsPermission();
  }

  /// Bildirime tıklandığında
  static void _onNotificationTapped(fln.NotificationResponse response) async {
    final payload = response.payload;
    if (payload != null && navigatorKey.currentState != null) {
      final context = navigatorKey.currentState!.context;

      // ViewModel'den aboneliği bul
      try {
        final viewModel = Provider.of<SubscriptionViewModel>(
          context,
          listen: false,
        );
        // Eğer abonelikler henüz yüklenmediyse bekle
        if (viewModel.allSubscriptions.isEmpty) {
          await viewModel.loadSubscriptions();
        }

        final subscription = viewModel.allSubscriptions.firstWhere(
          (s) => s.id == payload,
        );

        // Detay sayfasına git
        navigatorKey.currentState!.push(
          MaterialPageRoute(
            builder: (_) =>
                SubscriptionDetailScreen(subscription: subscription),
          ),
        );
      } catch (e) {
        debugPrint('Bildirim yönlendirme hatası: $e');
      }
    }
  }

  /// Abonelik için bildirimleri planla (7, 3, 1 gün önce)
  static Future<void> scheduleNotifications(
    SubscriptionModel subscription,
  ) async {
    if (subscription.isPaid) return;

    final dueDate = subscription.dueDate;
    final now = DateTime.now();

    // 7 gün önce bildirim
    final sevenDaysBefore = dueDate.subtract(const Duration(days: 7));
    if (sevenDaysBefore.isAfter(now)) {
      await _scheduleNotification(
        id: '${subscription.id}_7'.hashCode,
        title: '📅 Ödeme Yaklaşıyor',
        body:
            '${subscription.name} için ödeme 7 gün sonra: ${subscription.formattedAmount}',
        scheduledDate: sevenDaysBefore,
        payload: subscription.id,
      );
    }

    // 3 gün önce bildirim
    final threeDaysBefore = dueDate.subtract(const Duration(days: 3));
    if (threeDaysBefore.isAfter(now)) {
      await _scheduleNotification(
        id: '${subscription.id}_3'.hashCode,
        title: '⚠️ Ödeme Yaklaşıyor',
        body:
            '${subscription.name} için ödeme 3 gün sonra: ${subscription.formattedAmount}',
        scheduledDate: threeDaysBefore,
        payload: subscription.id,
      );
    }

    // 1 gün önce bildirim
    final oneDayBefore = dueDate.subtract(const Duration(days: 1));
    if (oneDayBefore.isAfter(now)) {
      await _scheduleNotification(
        id: '${subscription.id}_1'.hashCode,
        title: '🚨 Ödeme Son Gün!',
        body:
            '${subscription.name} için ödeme yarın: ${subscription.formattedAmount}',
        scheduledDate: oneDayBefore,
        payload: subscription.id,
      );
    } else if (dueDate.difference(now).inHours > 0) {
      // Eğer 1 gün kuralını kaçırdıysak ama hala ödeme günü gelmediyse (ve en az 1 saat varsa)
      // Hemen bildirim gönder (10 sn sonra)
      await _scheduleNotification(
        id: '${subscription.id}_1_late'.hashCode,
        title: '🚨 Ödeme Hatırlatması',
        body:
            '${subscription.name} için ödeme çok yakın: ${subscription.formattedAmount}',
        scheduledDate: now.add(const Duration(seconds: 10)),
        payload: subscription.id,
      );
    }
  }

  /// Belirli bir tarihte bildirim planla
  static Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    try {
      // uiLocalNotificationDateInterpretation hata verdigi icin kaldirildi.
      await _notifications.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledDate, tz.local),
        const fln.NotificationDetails(
          android: fln.AndroidNotificationDetails(
            'param_cepte_notifications',
            'Param Cepte Bildirimleri',
            channelDescription: 'Abonelik ve fatura ödeme hatırlatmaları',
            importance: fln.Importance.high,
            priority: fln.Priority.high,
            icon: '@mipmap/launcher_icon',
          ),
        ),
        androidScheduleMode: fln.AndroidScheduleMode.exactAllowWhileIdle,
        payload: payload,
      );
    } catch (e) {
      debugPrint('Bildirim planlanırken hata: $e');
      // Hata olsa bile akışı bozma, kullanıcıya kaydı eklet.
    }
  }

  /// Abonelik için tüm bildirimleri iptal et
  static Future<void> cancelNotifications(String subscriptionId) async {
    await _notifications.cancel('${subscriptionId}_7'.hashCode);
    await _notifications.cancel('${subscriptionId}_3'.hashCode);
    await _notifications.cancel('${subscriptionId}_1'.hashCode);
    await _notifications.cancel('${subscriptionId}_1_late'.hashCode);
  }

  /// Tüm bildirimleri iptal et
  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  /// Anında bildirim göster
  static Future<void> showInstantNotification({
    required String title,
    required String body,
  }) async {
    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch % 100000,
      title,
      body,
      const fln.NotificationDetails(
        android: fln.AndroidNotificationDetails(
          'param_cepte_notifications',
          'Param Cepte Bildirimleri',
          channelDescription: 'Abonelik ve fatura ödeme hatırlatmaları',
          importance: fln.Importance.high,
          priority: fln.Priority.high,
          icon: '@mipmap/launcher_icon',
        ),
      ),
    );
  }
}
