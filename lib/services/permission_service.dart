import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import 'notification_service.dart';

class PermissionService {
  /// Başlangıçta sadece gerekli olan (Bildirim) izinlerini ister
  static Future<void> requestInitialPermissions(BuildContext context) async {
    // 1. Bildirim İzni
    final notificationStatus = await Permission.notification.status;

    // Eğer izin verilmemişse dialog göster
    if (notificationStatus.isDenied || notificationStatus.isPermanentlyDenied) {
      if (context.mounted) {
        // Kullanıcıya neden izin istediğimizi gösteren dialog (Sadece ilk sefer veya reddedildiyse)
        // Ancak UX açısından direkt sistem dialogunu göstermek yerine önce açıklama yapmak iyi bir pratik olabilir.
        // Kullanıcının "iki kere soruyor" şikayeti, muhtemelen sistem dialoglarının arka arkaya gelmesinden.

        // Hızlı çözüm: Direkt izinleri iste, ama sırayla düzgünce.
        // Önce Notification, sonra Alarm.

        // NotificationService üzerinden izinleri iste (Hem bildirim hem alarm)
        // Bu daha kararlı çünkü plugin kendi içinde yönetiyor.
        await NotificationService.requestPermissions();
      }
    } else {
      // Zaten bildirim izni var, alarm iznini kontrol et/iste
      await NotificationService.requestPermissions();
    }

    // Depolama izni artık sadece yedekleme yapılırken istenecek (Lazy Loading)
  }

  /// Yedekleme için gerekli izinleri ister
  static Future<bool> requestStoragePermission(BuildContext context) async {
    if (Platform.isAndroid) {
      if (await Permission.storage.request().isGranted) {
        return true;
      }

      // Android 13+ için photos/audio gerekebilir, veya manageExternalStorage
      // Basitlik için tekrar storage kontrolü
      if (await Permission.storage.isPermanentlyDenied) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Yedekleme için ayarlardan depolama izni vermelisiniz.',
              ),
            ),
          );
        }
        return false;
      }
    }
    return true;
  }
}
