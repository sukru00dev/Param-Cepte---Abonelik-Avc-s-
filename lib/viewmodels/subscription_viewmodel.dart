import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/subscription_model.dart';
import '../models/category.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';
import '../services/backup_service.dart';

class SubscriptionViewModel extends ChangeNotifier {
  final Uuid _uuid = const Uuid();

  List<SubscriptionModel> _subscriptions = [];
  String _searchQuery = '';
  String? _selectedCategory;
  String? _lastPaymentMethod;

  /// Son kullanılan ödeme yöntemi
  String? get lastPaymentMethod => _lastPaymentMethod;

  /// Tüm abonelikler
  List<SubscriptionModel> get allSubscriptions => _subscriptions;

  /// Aktif (ödenmemiş) abonelikler
  List<SubscriptionModel> get activeSubscriptions =>
      _subscriptions.where((s) => !s.isPaid).toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

  /// Geçmiş (ödenmiş) abonelikler
  List<SubscriptionModel> get paidSubscriptions =>
      _subscriptions.where((s) => s.isPaid).toList()
        ..sort((a, b) => b.paidAt!.compareTo(a.paidAt!));

  /// Yaklaşan ödemeler (7 gün içinde)
  List<SubscriptionModel> get upcomingSubscriptions =>
      _subscriptions.where((s) => s.isUpcoming).toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

  /// Gecikmiş ödemeler
  List<SubscriptionModel> get overdueSubscriptions =>
      _subscriptions.where((s) => s.isOverdue).toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

  /// Filtrelenmiş abonelikler (arama + kategori)
  List<SubscriptionModel> get filteredSubscriptions {
    var filtered = activeSubscriptions;

    // Kategoriye göre filtrele
    if (_selectedCategory != null) {
      filtered = filtered
          .where((s) => s.category == _selectedCategory)
          .toList();
    }

    // Arama sorgusuna göre filtrele
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((s) {
        return s.name.toLowerCase().contains(query) ||
            (s.platform?.toLowerCase().contains(query) ?? false);
      }).toList();
    }

    return filtered;
  }

  /// Toplam aylık harcama (Ödenmiş + Ödenmemiş hepsi)
  double get totalMonthlyExpense {
    return _subscriptions.fold(0, (sum, sub) => sum + sub.amount);
  }

  /// Sadece ödenmiş olan toplam harcama
  double get totalPaidMonthlyExpense {
    return _subscriptions
        .where((s) => s.isPaid)
        .fold(0, (sum, sub) => sum + sub.amount);
  }

  /// Henüz ödenmemiş (bekleyen) toplam harcama
  double get totalRemainingMonthlyExpense {
    return _subscriptions
        .where((s) => !s.isPaid)
        .fold(0, (sum, sub) => sum + sub.amount);
  }

  /// Kategori bazlı harcamalar
  Map<SubscriptionCategory, double> get expensesByCategory {
    final Map<SubscriptionCategory, double> expenses = {};
    for (var sub in activeSubscriptions) {
      final category = sub.categoryEnum;
      expenses[category] = (expenses[category] ?? 0) + sub.amount;
    }
    return expenses;
  }

  /// Veritabanından yükle
  Future<void> loadSubscriptions() async {
    _subscriptions = DatabaseService.getAllSubscriptions();

    // Varsayılan sıralama: Tarihe göre (Yakın tarih en üstte)
    _subscriptions.sort((a, b) => a.dueDate.compareTo(b.dueDate));

    await loadCustomPlatforms();
    notifyListeners();

    // Bildirimleri arka planda yenile (UI'ı bekletmeden)
    _refreshNotifications();
  }

  /// Bildirimleri yenile (Arka plan işlemi)
  Future<void> _refreshNotifications() async {
    for (var sub in activeSubscriptions) {
      await NotificationService.scheduleNotifications(sub);
    }
  }

  /// Yeni abonelik ekle
  Future<void> addSubscription(SubscriptionModel subscription) async {
    final newSubscription = subscription.copyWith(
      id: _uuid.v4(),
      createdAt: DateTime.now(),
    );
    await DatabaseService.addSubscription(newSubscription);
    await NotificationService.scheduleNotifications(newSubscription);

    // Son ödeme yöntemini güncelle
    if (subscription.paymentMethod.isNotEmpty) {
      _lastPaymentMethod = subscription.paymentMethod;
    }

    await loadSubscriptions();
  }

  /// Abonelik güncelle
  Future<void> updateSubscription(SubscriptionModel subscription) async {
    await DatabaseService.updateSubscription(subscription);
    await NotificationService.cancelNotifications(subscription.id);
    if (!subscription.isPaid) {
      await NotificationService.scheduleNotifications(subscription);
    }
    await loadSubscriptions();
  }

  /// Abonelik sil
  Future<void> deleteSubscription(String id) async {
    await DatabaseService.deleteSubscription(id);
    await NotificationService.cancelNotifications(id);
    await loadSubscriptions();
  }

  /// Tüm verileri sil
  Future<void> deleteAllData() async {
    for (var sub in _subscriptions) {
      await NotificationService.cancelNotifications(sub.id);
    }
    await DatabaseService.clearAll();
    await loadSubscriptions();
  }

  /// Ödendi olarak işaretle
  Future<void> markAsPaid(String id) async {
    final subscription = _subscriptions.firstWhere((s) => s.id == id);
    final updatedSub = subscription.copyWith(
      isPaid: true,
      paidAt: DateTime.now(),
    );
    await updateSubscription(updatedSub);

    // Tekrarlayan abonelik ise yeni kayıt oluştur
    if (subscription.isRecurring) {
      await _createNextSubscription(subscription);
    }
  }

  /// Sonraki ödeme için otomatik kayıt oluştur
  Future<void> _createNextSubscription(SubscriptionModel subscription) async {
    DateTime nextDueDate = subscription.dueDate;

    if (subscription.recurringType == 'monthly') {
      // Ay ekleme işlemi (Ay sonu günleri için düzeltme ile)
      // Örnek: 31 Ocak + 1 Ay -> 28/29 Şubat (Mart'a taşmaz)
      int nextYear = nextDueDate.year;
      int nextMonth = nextDueDate.month + 1;

      if (nextMonth > 12) {
        nextYear++;
        nextMonth = 1;
      }

      // Yeni ayın kaç gün çektiğini bul
      int daysInNextMonth = DateTime(nextYear, nextMonth + 1, 0).day;

      // Eğer mevcut gün, yeni ayın gün sayısından fazlaysa, ayın son gününe sabitle
      int nextDay = nextDueDate.day > daysInNextMonth
          ? daysInNextMonth
          : nextDueDate.day;

      nextDueDate = DateTime(nextYear, nextMonth, nextDay);
    } else if (subscription.recurringType == 'yearly') {
      // Yıl ekleme (Şubat 29 kontrolü)
      int nextYear = nextDueDate.year + 1;
      int nextMonth = nextDueDate.month;
      int nextDay = nextDueDate.day;

      // Eğer 29 Şubat ise ve gelecek yıl artık yıl değilse 28 Şubat yap
      if (nextMonth == 2 && nextDay == 29) {
        bool isLeapYear =
            (nextYear % 4 == 0) &&
            ((nextYear % 100 != 0) || (nextYear % 400 == 0));
        if (!isLeapYear) {
          nextDay = 28;
        }
      }

      nextDueDate = DateTime(nextYear, nextMonth, nextDay);
    } else if (subscription.recurringType == 'weekly') {
      nextDueDate = nextDueDate.add(const Duration(days: 7));
    } else if (subscription.recurringType == 'quarterly') {
      // Çeyrek ekleme (3 ay)
      int nextYear = nextDueDate.year;
      int nextMonth = nextDueDate.month + 3;

      // Yıl atlamasını hesapla
      while (nextMonth > 12) {
        nextYear++;
        nextMonth -= 12;
      }

      int daysInNextMonth = DateTime(nextYear, nextMonth + 1, 0).day;
      int nextDay = nextDueDate.day > daysInNextMonth
          ? daysInNextMonth
          : nextDueDate.day;

      nextDueDate = DateTime(nextYear, nextMonth, nextDay);
    } else {
      // one_time veya unknown ise işlem yapma
      return;
    }

    final newSubscription = subscription.copyWith(
      id: _uuid.v4(),
      dueDate: nextDueDate,
      isPaid: false,
      paidAt: null,
      createdAt: DateTime.now(),
    );

    await addSubscription(newSubscription);
  }

  /// Arama sorgusu ayarla
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Kategori filtresi ayarla
  void setCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  /// Son kullanılan ödeme yöntemlerini getir
  List<String> get recentPaymentMethods {
    final methods = _subscriptions
        .map((s) => s.paymentMethod)
        .where((m) => m.isNotEmpty)
        .toSet()
        .toList();
    return methods;
  }

  /// Filtreleri temizle
  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    notifyListeners();
  }

  List<String> _customPlatforms = [];
  List<String> get customPlatforms => _customPlatforms;

  Future<void> loadCustomPlatforms() async {
    _customPlatforms = DatabaseService.getCustomPlatforms();
    notifyListeners();
  }

  Future<void> addCustomPlatform(String platform) async {
    if (!_customPlatforms.contains(platform)) {
      await DatabaseService.addCustomPlatform(platform);
      await loadCustomPlatforms();
    }
  }

  /// Yedek oluştur
  Future<void> createBackup(BuildContext context) async {
    await BackupService.createBackup(context);
  }

  /// Yedeği geri yükle
  Future<void> restoreBackup(BuildContext context) async {
    await BackupService.restoreBackup(context);
    await loadSubscriptions(); // UI'ı güncelle
  }
}
