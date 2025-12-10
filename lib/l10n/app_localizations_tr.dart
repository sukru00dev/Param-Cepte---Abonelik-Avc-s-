// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Param Cepte';

  @override
  String get welcome => 'Hoş Geldiniz';

  @override
  String get totalExpense => 'Toplam Harcama';

  @override
  String get thisMonth => 'Bu Ay Ödenen';

  @override
  String get addNew => 'Yeni Ekle';

  @override
  String get settings => 'Ayarlar';

  @override
  String get dashboardTitle => 'Param Cepte';

  @override
  String get budgetWarningTitle => 'Bütçe Aşımı!';

  @override
  String budgetWarningMessage(Object categories) {
    return '$categories kategorisinde limit aşıldı.';
  }

  @override
  String get categoryDistribution => 'Kategori Dağılımı';

  @override
  String get upcomingPayments => 'Yaklaşan Ödemeler';

  @override
  String get allSubscriptions => 'Tüm Abonelikler';

  @override
  String get noSubscriptions => 'Henüz abonelik eklenmemiş';

  @override
  String get clickForCategoryDistribution => 'Kategori dağılımı için tıklayın';

  @override
  String get statusPaid => 'Ödendi';

  @override
  String get statusOverdue => 'Gecikti';

  @override
  String get statusUpcoming => 'Yaklaşıyor';

  @override
  String statusDaysLeft(Object days) {
    return '$days gün';
  }

  @override
  String get alreadyPaidMessage => 'Bu abonelik zaten ödenmiş.';

  @override
  String get actionPay => 'Öde';

  @override
  String get actionEdit => 'Düzenle';

  @override
  String get actionDelete => 'Sil';

  @override
  String get deleteSubscriptionTitle => 'Aboneliği Sil';

  @override
  String deleteSubscriptionMessage(Object name) {
    return '$name aboneliğini silmek istediğinize emin misiniz?';
  }

  @override
  String get cancel => 'İptal';

  @override
  String get delete => 'Sil';

  @override
  String get navSummary => 'Özet';

  @override
  String get navCalendar => 'Takvim';

  @override
  String get navStats => 'İstatistik';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get categoryEntertainment => 'Eğlence';

  @override
  String get categoryBills => 'Faturalar';

  @override
  String get categoryTransportation => 'Ulaşım';

  @override
  String get categoryShopping => 'Alışveriş';

  @override
  String get categoryHealth => 'Sağlık';

  @override
  String get categoryEducation => 'Eğitim';

  @override
  String get categorySubscriptions => 'Dijital Servisler';

  @override
  String get categoryOther => 'Diğer';

  @override
  String get platformOptional => 'Platform (Opsiyonel)';

  @override
  String get noPlatformForCategory =>
      'Bu kategori için önceden tanımlı platform yok';

  @override
  String get other => 'Diğer';

  @override
  String get newSubscription => 'Yeni Abonelik';

  @override
  String get editSubscription => 'Düzenle';

  @override
  String get appearance => 'Görünüm';

  @override
  String get darkMode => 'Karanlık Mod';

  @override
  String get lightMode => 'Aydınlık Mod';

  @override
  String get dataManagement => 'Veri Yönetimi';

  @override
  String get backupData => 'Yedekle';

  @override
  String get backupDesc => 'Verileri dışa aktar';

  @override
  String get restoreData => 'Geri Yükle';

  @override
  String get restoreDesc => 'Verileri içe aktar';

  @override
  String get deleteAllData => 'Tüm Verileri Sil';

  @override
  String get deleteAllDesc => 'Uygulamayı sıfırla';

  @override
  String get about => 'Hakkında';

  @override
  String get privacyPolicy => 'Gizlilik Politikası';

  @override
  String get developer => 'Geliştirici';

  @override
  String get version => 'Versiyon';

  @override
  String get backupSuccessTitle => 'Yedek Alındı';

  @override
  String backupSuccessMessage(Object path) {
    return 'Yedekleme başarıyla oluşturuldu: $path';
  }

  @override
  String get restoreSuccessTitle => 'Geri Yükleme Başarılı';

  @override
  String get restoreSuccessMessage => 'Veriler başarıyla geri yüklendi.';

  @override
  String get errorTitle => 'Hata';

  @override
  String get deleteAllConfirmTitle => 'Tüm Verileri Sil?';

  @override
  String get deleteAllConfirmMessage =>
      'Tüm abonelikleriniz ve ayarlarınız silinecek. Bu işlem geri alınamaz.';

  @override
  String get confirmDelete => 'Evet, Sil';

  @override
  String get themeDesc => 'Uygulama temasını değiştir';

  @override
  String get security => 'Güvenlik';

  @override
  String get appLock => 'Uygulama Kilidi';

  @override
  String get securityDesc => 'Girişte FaceID/Parmak İzi iste';

  @override
  String get financial => 'Finansal';

  @override
  String get budgetSettings => 'Bütçe Ayarları';

  @override
  String get budgetDesc => 'Kategori bazlı harcama limitleri';

  @override
  String get notifications => 'Bildirimler';

  @override
  String get notificationsEnable => 'Bildirimleri Aç';

  @override
  String get notificationsDesc => 'Ödeme hatırlatmaları al';

  @override
  String get testNotification => 'Bildirim Testi';

  @override
  String get testNotificationDesc => 'Örnek bir bildirim gönder';

  @override
  String get application => 'Uygulama';

  @override
  String get rateUs => 'Bizi Değerlendirin';

  @override
  String get rateUsDesc => 'Uygulamayı oylayın';

  @override
  String get privacyDesc => 'Verilerinizin güvenliği hakkında';

  @override
  String get otherApps => 'Diğer Uygulamalarımız';

  @override
  String get otherAppsDesc => 'Geliştirdiğimiz diğer uygulamalar';

  @override
  String get statisticsTitle => 'İstatistikler';

  @override
  String get monthly => 'Aylık';

  @override
  String get yearly => 'Yıllık';

  @override
  String get estimatedMonthlyExpense => 'Tahmini Aylık Gider';

  @override
  String get averageMonthlyExpense => 'Ortalama Aylık Gider';

  @override
  String get highestCategory => 'En Yüksek Kategori';

  @override
  String get highestSubscription => 'En Yüksek Abonelik';

  @override
  String get noData => 'Veri yok';

  @override
  String get calendarTitle => 'Takvim';

  @override
  String get today => 'Bugün';

  @override
  String get budgetLimit => 'Harcama Limiti';

  @override
  String get setBudgetLimit => 'Harcama limiti belirleyin';

  @override
  String get totalPayments => 'Toplam Ödeme';

  @override
  String get totalAmount => 'Toplam Tutar';

  @override
  String get statisticsMotto => 'Sadece İstatistik Tutulsun';

  @override
  String get subscriptionDetails => 'Abonelik Bazında Detaylar';

  @override
  String get pay => 'Öde';

  @override
  String deleteSubscriptionConfirm(Object name) {
    return '$name aboneliğini silmek istediğinize emin misiniz?';
  }

  @override
  String get paymentCount => 'Ödeme Sayısı';

  @override
  String get average => 'Ortalama';

  @override
  String get lastPayment => 'Son Ödeme';

  @override
  String get none => 'Yok';

  @override
  String markedAsPaid(Object name) {
    return '$name ödendi olarak işaretlendi';
  }

  @override
  String get selectDate => 'Tarih Seç';

  @override
  String get payments => 'Ödemeler';

  @override
  String get noPaymentsDate => 'Bu tarihte ödeme yok';

  @override
  String get save => 'Kaydet';

  @override
  String get budgetDescription =>
      'Kategoriler için aylık harcama limiti belirleyin. Limiti aşarsanız uyarı alırsınız.';

  @override
  String limitDisplay(Object amount) {
    return 'Limit: $amount';
  }

  @override
  String get noLimit => 'Limit Yok';

  @override
  String get close => 'Kapat';

  @override
  String categoryLimit(Object category) {
    return '$category Limiti';
  }

  @override
  String get enterAmountHint => 'Tutar girin (Örn: 500)';

  @override
  String get reset => 'Sıfırla';

  @override
  String get catEntertainment => 'Eğlence';

  @override
  String get catBills => 'Faturalar';

  @override
  String get catSubscriptions => 'Abonelikler';

  @override
  String get catOther => 'Diğer';

  @override
  String get payCash => 'Nakit';

  @override
  String get payCreditCard => 'Kredi Kartı';

  @override
  String get payDebitCard => 'Banka Kartı';

  @override
  String get payBank => 'Banka Hesabı';

  @override
  String get payDigital => 'Dijital Cüzdan';

  @override
  String get authRequired => 'Kimlik Doğrulama Gerekli';

  @override
  String get authDescription =>
      'Uygulamaya erişmek için lütfen kimliğinizi doğrulayın.';

  @override
  String get retry => 'Tekrar Dene';

  @override
  String get tagline => 'Finansal Özgürlüğünüz';

  @override
  String get selectPaymentMethodHint => 'Ödeme Yöntemi Seçin veya Yazın';

  @override
  String get labelCategory => 'Kategori';

  @override
  String get payOther => 'Diğer';

  @override
  String get subscriptionName => 'Abonelik Adı';

  @override
  String get subscriptionNameHint => 'Örn: Netflix, Spotify';

  @override
  String get amount => 'Tutar';

  @override
  String get dueDate => 'Son Ödeme Tarihi';

  @override
  String get recurringFrequency => 'Tekrarlama Sıklığı';

  @override
  String get paymentMethod => 'Ödeme Yöntemi';

  @override
  String get notes => 'Notlar';

  @override
  String get notesHint => 'Eklemek istediğiniz notlar...';

  @override
  String get platformParams => 'Platform Adı';

  @override
  String get platformParamsHint => 'Örn: Dijital Platform';

  @override
  String get ok => 'Tamam';

  @override
  String get requiredField => 'Bu alan zorunludur';
}
