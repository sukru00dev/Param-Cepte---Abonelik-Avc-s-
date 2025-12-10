import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import '../models/subscription_model.dart';
import 'database_service.dart';
import 'notification_service.dart';
import 'permission_service.dart';

class BackupService {
  /// Yedek oluştur ve paylaş
  static Future<void> createBackup(BuildContext context) async {
    try {
      // 1. Verileri al
      final subscriptions = DatabaseService.getAllSubscriptions();
      if (subscriptions.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Yedeklenecek veri bulunamadı.')),
        );
        return;
      }

      // 2. JSON'a dönüştür
      final List<Map<String, dynamic>> jsonList = subscriptions
          .map((s) => s.toJson())
          .toList();
      final String jsonString = jsonEncode(jsonList);

      // 3. Dosyaya kaydet
      // İzin kontrolü (Lazy)
      final hasPermission = await PermissionService.requestStoragePermission(
        context,
      );
      if (!hasPermission) return;

      final directory = await getTemporaryDirectory();
      final dateStr = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
      final fileName = 'param_cepte_backup_$dateStr.json';
      final file = File('${directory.path}/$fileName');
      await file.writeAsString(jsonString);

      // 4. Paylaş
      await Share.shareXFiles([
        XFile(file.path),
      ], text: 'Param Cepte Yedek Dosyası ($dateStr)');
    } catch (e) {
      debugPrint('Backup error: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Yedekleme hatası: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Yedeği geri yükle
  static Future<void> restoreBackup(BuildContext context) async {
    try {
      // İzin kontrolü (Lazy)
      final hasPermission = await PermissionService.requestStoragePermission(
        context,
      );
      if (!hasPermission) return;

      // 1. Dosya seç
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null || result.files.single.path == null) {
        return; // İptal edildi
      }

      final file = File(result.files.single.path!);
      final jsonString = await file.readAsString();

      // 2. JSON'ı parse et
      final List<dynamic> jsonList = jsonDecode(jsonString);
      final List<SubscriptionModel> restoredSubscriptions = jsonList
          .map((json) => SubscriptionModel.fromJson(json))
          .toList();

      if (restoredSubscriptions.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Dosyada veri bulunamadı.')),
          );
        }
        return;
      }

      // 3. Onay iste
      if (!context.mounted) return;
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Yedeği Geri Yükle'),
          content: Text(
            '${restoredSubscriptions.length} adet abonelik geri yüklenecek.\n\nMevcut veriler silinip üzerine yazılacak. Onaylıyor musunuz?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('İptal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Geri Yükle',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      );

      if (confirm != true) return;

      // 4. Veritabanını güncelle
      // Önce mevcut bildirimleri iptal et
      await NotificationService.cancelAllNotifications();

      // Veritabanını temizle
      await DatabaseService.clearAll();

      // 124-127 satırları arasındaki eski silme döngüsü kaldırıldı.

      // Yeni verileri ekle
      for (var sub in restoredSubscriptions) {
        await DatabaseService.addSubscription(sub);
        // Bildirimleri planla (ödenmemişse)
        if (!sub.isPaid) {
          await NotificationService.scheduleNotifications(sub);
        }
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Yedek başarıyla geri yüklendi!'),
            backgroundColor: Colors.green,
          ),
        );
        // Uygulamayı yenilemek gerekebilir, ViewModel'i güncellemek için
        // Ancak bu metod statik, ViewModel'e erişimimiz yok.
        // Kullanıcıya sayfayı yenilemesi gerektiğini söyleyebiliriz veya
        // ViewModel üzerinden bu işlemi yapmalıyız.
        // En doğrusu bu lojiği ViewModel'e taşımak veya ViewModel'den çağırmak.
      }
    } catch (e) {
      debugPrint('Restore error: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Geri yükleme hatası: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
