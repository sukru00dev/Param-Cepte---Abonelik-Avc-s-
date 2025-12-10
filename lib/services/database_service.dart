import 'package:hive_flutter/hive_flutter.dart';
import '../models/subscription_model.dart';

class DatabaseService {
  static const String _boxName = 'subscriptions';
  static Box<SubscriptionModel>? _box;
  static const String _platformBoxName = 'custom_platforms';
  static Box<String>? _platformBox;

  /// Hive veritabanını başlat
  static Future<void> init() async {
    _box = await Hive.openBox<SubscriptionModel>(_boxName);
    _platformBox = await Hive.openBox<String>(_platformBoxName);
  }

  /// Box'ı al
  static Box<SubscriptionModel> get box {
    if (_box == null) {
      throw Exception('Hive henüz başlatılmadı. initHive() metodunu çağırın.');
    }
    return _box!;
  }

  /// Yeni abonelik ekle
  static Future<void> addSubscription(SubscriptionModel subscription) async {
    await box.put(subscription.id, subscription);
  }

  /// Abonelik güncelle
  static Future<void> updateSubscription(SubscriptionModel subscription) async {
    await box.put(subscription.id, subscription);
  }

  /// Abonelik sil
  static Future<void> deleteSubscription(String id) async {
    await box.delete(id);
  }

  /// Tüm verileri sil (Box'ı temizle)
  static Future<void> clearAll() async {
    await box.clear();
    await _platformBox?.clear();
  }

  /// Tüm abonelikleri getir
  static List<SubscriptionModel> getAllSubscriptions() {
    return box.values.toList();
  }

  /// Özel platformları getir
  static List<String> getCustomPlatforms() {
    if (_platformBox == null) return [];
    return _platformBox!.values.toList();
  }

  /// Özel platform ekle
  static Future<void> addCustomPlatform(String platform) async {
    if (_platformBox != null && !_platformBox!.values.contains(platform)) {
      await _platformBox!.add(platform);
    }
  }
}
