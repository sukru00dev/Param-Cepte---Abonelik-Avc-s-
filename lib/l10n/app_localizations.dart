import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In tr, this message translates to:
  /// **'Param Cepte'**
  String get appTitle;

  /// No description provided for @welcome.
  ///
  /// In tr, this message translates to:
  /// **'Hoş Geldiniz'**
  String get welcome;

  /// No description provided for @totalExpense.
  ///
  /// In tr, this message translates to:
  /// **'Toplam Harcama'**
  String get totalExpense;

  /// No description provided for @thisMonth.
  ///
  /// In tr, this message translates to:
  /// **'Bu Ay Ödenen'**
  String get thisMonth;

  /// No description provided for @addNew.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Ekle'**
  String get addNew;

  /// No description provided for @settings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settings;

  /// No description provided for @dashboardTitle.
  ///
  /// In tr, this message translates to:
  /// **'Param Cepte'**
  String get dashboardTitle;

  /// No description provided for @budgetWarningTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bütçe Aşımı!'**
  String get budgetWarningTitle;

  /// No description provided for @budgetWarningMessage.
  ///
  /// In tr, this message translates to:
  /// **'{categories} kategorisinde limit aşıldı.'**
  String budgetWarningMessage(Object categories);

  /// No description provided for @categoryDistribution.
  ///
  /// In tr, this message translates to:
  /// **'Kategori Dağılımı'**
  String get categoryDistribution;

  /// No description provided for @upcomingPayments.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşan Ödemeler'**
  String get upcomingPayments;

  /// No description provided for @allSubscriptions.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Abonelikler'**
  String get allSubscriptions;

  /// No description provided for @noSubscriptions.
  ///
  /// In tr, this message translates to:
  /// **'Henüz abonelik eklenmemiş'**
  String get noSubscriptions;

  /// No description provided for @clickForCategoryDistribution.
  ///
  /// In tr, this message translates to:
  /// **'Kategori dağılımı için tıklayın'**
  String get clickForCategoryDistribution;

  /// No description provided for @statusPaid.
  ///
  /// In tr, this message translates to:
  /// **'Ödendi'**
  String get statusPaid;

  /// No description provided for @statusOverdue.
  ///
  /// In tr, this message translates to:
  /// **'Gecikti'**
  String get statusOverdue;

  /// No description provided for @statusUpcoming.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşıyor'**
  String get statusUpcoming;

  /// No description provided for @statusDaysLeft.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün'**
  String statusDaysLeft(Object days);

  /// No description provided for @alreadyPaidMessage.
  ///
  /// In tr, this message translates to:
  /// **'Bu abonelik zaten ödenmiş.'**
  String get alreadyPaidMessage;

  /// No description provided for @actionPay.
  ///
  /// In tr, this message translates to:
  /// **'Öde'**
  String get actionPay;

  /// No description provided for @actionEdit.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get actionEdit;

  /// No description provided for @actionDelete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get actionDelete;

  /// No description provided for @deleteSubscriptionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aboneliği Sil'**
  String get deleteSubscriptionTitle;

  /// No description provided for @deleteSubscriptionMessage.
  ///
  /// In tr, this message translates to:
  /// **'{name} aboneliğini silmek istediğinize emin misiniz?'**
  String deleteSubscriptionMessage(Object name);

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get delete;

  /// No description provided for @navSummary.
  ///
  /// In tr, this message translates to:
  /// **'Özet'**
  String get navSummary;

  /// No description provided for @navCalendar.
  ///
  /// In tr, this message translates to:
  /// **'Takvim'**
  String get navCalendar;

  /// No description provided for @navStats.
  ///
  /// In tr, this message translates to:
  /// **'İstatistik'**
  String get navStats;

  /// No description provided for @navSettings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get navSettings;

  /// No description provided for @categoryEntertainment.
  ///
  /// In tr, this message translates to:
  /// **'Eğlence'**
  String get categoryEntertainment;

  /// No description provided for @categoryBills.
  ///
  /// In tr, this message translates to:
  /// **'Faturalar'**
  String get categoryBills;

  /// No description provided for @categoryTransportation.
  ///
  /// In tr, this message translates to:
  /// **'Ulaşım'**
  String get categoryTransportation;

  /// No description provided for @categoryShopping.
  ///
  /// In tr, this message translates to:
  /// **'Alışveriş'**
  String get categoryShopping;

  /// No description provided for @categoryHealth.
  ///
  /// In tr, this message translates to:
  /// **'Sağlık'**
  String get categoryHealth;

  /// No description provided for @categoryEducation.
  ///
  /// In tr, this message translates to:
  /// **'Eğitim'**
  String get categoryEducation;

  /// No description provided for @categorySubscriptions.
  ///
  /// In tr, this message translates to:
  /// **'Dijital Servisler'**
  String get categorySubscriptions;

  /// No description provided for @categoryOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get categoryOther;

  /// No description provided for @platformOptional.
  ///
  /// In tr, this message translates to:
  /// **'Platform (Opsiyonel)'**
  String get platformOptional;

  /// No description provided for @noPlatformForCategory.
  ///
  /// In tr, this message translates to:
  /// **'Bu kategori için önceden tanımlı platform yok'**
  String get noPlatformForCategory;

  /// No description provided for @other.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get other;

  /// No description provided for @newSubscription.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Abonelik'**
  String get newSubscription;

  /// No description provided for @editSubscription.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get editSubscription;

  /// No description provided for @appearance.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm'**
  String get appearance;

  /// No description provided for @darkMode.
  ///
  /// In tr, this message translates to:
  /// **'Karanlık Mod'**
  String get darkMode;

  /// No description provided for @lightMode.
  ///
  /// In tr, this message translates to:
  /// **'Aydınlık Mod'**
  String get lightMode;

  /// No description provided for @dataManagement.
  ///
  /// In tr, this message translates to:
  /// **'Veri Yönetimi'**
  String get dataManagement;

  /// No description provided for @backupData.
  ///
  /// In tr, this message translates to:
  /// **'Yedekle'**
  String get backupData;

  /// No description provided for @backupDesc.
  ///
  /// In tr, this message translates to:
  /// **'Verileri dışa aktar'**
  String get backupDesc;

  /// No description provided for @restoreData.
  ///
  /// In tr, this message translates to:
  /// **'Geri Yükle'**
  String get restoreData;

  /// No description provided for @restoreDesc.
  ///
  /// In tr, this message translates to:
  /// **'Verileri içe aktar'**
  String get restoreDesc;

  /// No description provided for @deleteAllData.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Verileri Sil'**
  String get deleteAllData;

  /// No description provided for @deleteAllDesc.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamayı sıfırla'**
  String get deleteAllDesc;

  /// No description provided for @about.
  ///
  /// In tr, this message translates to:
  /// **'Hakkında'**
  String get about;

  /// No description provided for @privacyPolicy.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik Politikası'**
  String get privacyPolicy;

  /// No description provided for @developer.
  ///
  /// In tr, this message translates to:
  /// **'Geliştirici'**
  String get developer;

  /// No description provided for @version.
  ///
  /// In tr, this message translates to:
  /// **'Versiyon'**
  String get version;

  /// No description provided for @backupSuccessTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yedek Alındı'**
  String get backupSuccessTitle;

  /// No description provided for @backupSuccessMessage.
  ///
  /// In tr, this message translates to:
  /// **'Yedekleme başarıyla oluşturuldu: {path}'**
  String backupSuccessMessage(Object path);

  /// No description provided for @restoreSuccessTitle.
  ///
  /// In tr, this message translates to:
  /// **'Geri Yükleme Başarılı'**
  String get restoreSuccessTitle;

  /// No description provided for @restoreSuccessMessage.
  ///
  /// In tr, this message translates to:
  /// **'Veriler başarıyla geri yüklendi.'**
  String get restoreSuccessMessage;

  /// No description provided for @errorTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hata'**
  String get errorTitle;

  /// No description provided for @deleteAllConfirmTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Verileri Sil?'**
  String get deleteAllConfirmTitle;

  /// No description provided for @deleteAllConfirmMessage.
  ///
  /// In tr, this message translates to:
  /// **'Tüm abonelikleriniz ve ayarlarınız silinecek. Bu işlem geri alınamaz.'**
  String get deleteAllConfirmMessage;

  /// No description provided for @confirmDelete.
  ///
  /// In tr, this message translates to:
  /// **'Evet, Sil'**
  String get confirmDelete;

  /// No description provided for @themeDesc.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama temasını değiştir'**
  String get themeDesc;

  /// No description provided for @security.
  ///
  /// In tr, this message translates to:
  /// **'Güvenlik'**
  String get security;

  /// No description provided for @appLock.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama Kilidi'**
  String get appLock;

  /// No description provided for @securityDesc.
  ///
  /// In tr, this message translates to:
  /// **'Girişte FaceID/Parmak İzi iste'**
  String get securityDesc;

  /// No description provided for @financial.
  ///
  /// In tr, this message translates to:
  /// **'Finansal'**
  String get financial;

  /// No description provided for @budgetSettings.
  ///
  /// In tr, this message translates to:
  /// **'Bütçe Ayarları'**
  String get budgetSettings;

  /// No description provided for @budgetDesc.
  ///
  /// In tr, this message translates to:
  /// **'Kategori bazlı harcama limitleri'**
  String get budgetDesc;

  /// No description provided for @notifications.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get notifications;

  /// No description provided for @notificationsEnable.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimleri Aç'**
  String get notificationsEnable;

  /// No description provided for @notificationsDesc.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme hatırlatmaları al'**
  String get notificationsDesc;

  /// No description provided for @testNotification.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim Testi'**
  String get testNotification;

  /// No description provided for @testNotificationDesc.
  ///
  /// In tr, this message translates to:
  /// **'Örnek bir bildirim gönder'**
  String get testNotificationDesc;

  /// No description provided for @application.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama'**
  String get application;

  /// No description provided for @rateUs.
  ///
  /// In tr, this message translates to:
  /// **'Bizi Değerlendirin'**
  String get rateUs;

  /// No description provided for @rateUsDesc.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamayı oylayın'**
  String get rateUsDesc;

  /// No description provided for @privacyDesc.
  ///
  /// In tr, this message translates to:
  /// **'Verilerinizin güvenliği hakkında'**
  String get privacyDesc;

  /// No description provided for @otherApps.
  ///
  /// In tr, this message translates to:
  /// **'Diğer Uygulamalarımız'**
  String get otherApps;

  /// No description provided for @otherAppsDesc.
  ///
  /// In tr, this message translates to:
  /// **'Geliştirdiğimiz diğer uygulamalar'**
  String get otherAppsDesc;

  /// No description provided for @statisticsTitle.
  ///
  /// In tr, this message translates to:
  /// **'İstatistikler'**
  String get statisticsTitle;

  /// No description provided for @monthly.
  ///
  /// In tr, this message translates to:
  /// **'Aylık'**
  String get monthly;

  /// No description provided for @yearly.
  ///
  /// In tr, this message translates to:
  /// **'Yıllık'**
  String get yearly;

  /// No description provided for @estimatedMonthlyExpense.
  ///
  /// In tr, this message translates to:
  /// **'Tahmini Aylık Gider'**
  String get estimatedMonthlyExpense;

  /// No description provided for @averageMonthlyExpense.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama Aylık Gider'**
  String get averageMonthlyExpense;

  /// No description provided for @highestCategory.
  ///
  /// In tr, this message translates to:
  /// **'En Yüksek Kategori'**
  String get highestCategory;

  /// No description provided for @highestSubscription.
  ///
  /// In tr, this message translates to:
  /// **'En Yüksek Abonelik'**
  String get highestSubscription;

  /// No description provided for @noData.
  ///
  /// In tr, this message translates to:
  /// **'Veri yok'**
  String get noData;

  /// No description provided for @calendarTitle.
  ///
  /// In tr, this message translates to:
  /// **'Takvim'**
  String get calendarTitle;

  /// No description provided for @today.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get today;

  /// No description provided for @budgetLimit.
  ///
  /// In tr, this message translates to:
  /// **'Harcama Limiti'**
  String get budgetLimit;

  /// No description provided for @setBudgetLimit.
  ///
  /// In tr, this message translates to:
  /// **'Harcama limiti belirleyin'**
  String get setBudgetLimit;

  /// No description provided for @totalPayments.
  ///
  /// In tr, this message translates to:
  /// **'Toplam Ödeme'**
  String get totalPayments;

  /// No description provided for @totalAmount.
  ///
  /// In tr, this message translates to:
  /// **'Toplam Tutar'**
  String get totalAmount;

  /// No description provided for @statisticsMotto.
  ///
  /// In tr, this message translates to:
  /// **'Sadece İstatistik Tutulsun'**
  String get statisticsMotto;

  /// No description provided for @subscriptionDetails.
  ///
  /// In tr, this message translates to:
  /// **'Abonelik Bazında Detaylar'**
  String get subscriptionDetails;

  /// No description provided for @pay.
  ///
  /// In tr, this message translates to:
  /// **'Öde'**
  String get pay;

  /// No description provided for @deleteSubscriptionConfirm.
  ///
  /// In tr, this message translates to:
  /// **'{name} aboneliğini silmek istediğinize emin misiniz?'**
  String deleteSubscriptionConfirm(Object name);

  /// No description provided for @paymentCount.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme Sayısı'**
  String get paymentCount;

  /// No description provided for @average.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama'**
  String get average;

  /// No description provided for @lastPayment.
  ///
  /// In tr, this message translates to:
  /// **'Son Ödeme'**
  String get lastPayment;

  /// No description provided for @none.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get none;

  /// No description provided for @markedAsPaid.
  ///
  /// In tr, this message translates to:
  /// **'{name} ödendi olarak işaretlendi'**
  String markedAsPaid(Object name);

  /// No description provided for @selectDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarih Seç'**
  String get selectDate;

  /// No description provided for @payments.
  ///
  /// In tr, this message translates to:
  /// **'Ödemeler'**
  String get payments;

  /// No description provided for @noPaymentsDate.
  ///
  /// In tr, this message translates to:
  /// **'Bu tarihte ödeme yok'**
  String get noPaymentsDate;

  /// No description provided for @save.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get save;

  /// No description provided for @budgetDescription.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriler için aylık harcama limiti belirleyin. Limiti aşarsanız uyarı alırsınız.'**
  String get budgetDescription;

  /// No description provided for @limitDisplay.
  ///
  /// In tr, this message translates to:
  /// **'Limit: {amount}'**
  String limitDisplay(Object amount);

  /// No description provided for @noLimit.
  ///
  /// In tr, this message translates to:
  /// **'Limit Yok'**
  String get noLimit;

  /// No description provided for @close.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get close;

  /// No description provided for @categoryLimit.
  ///
  /// In tr, this message translates to:
  /// **'{category} Limiti'**
  String categoryLimit(Object category);

  /// No description provided for @enterAmountHint.
  ///
  /// In tr, this message translates to:
  /// **'Tutar girin (Örn: 500)'**
  String get enterAmountHint;

  /// No description provided for @reset.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırla'**
  String get reset;

  /// No description provided for @catEntertainment.
  ///
  /// In tr, this message translates to:
  /// **'Eğlence'**
  String get catEntertainment;

  /// No description provided for @catBills.
  ///
  /// In tr, this message translates to:
  /// **'Faturalar'**
  String get catBills;

  /// No description provided for @catSubscriptions.
  ///
  /// In tr, this message translates to:
  /// **'Abonelikler'**
  String get catSubscriptions;

  /// No description provided for @catOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get catOther;

  /// No description provided for @payCash.
  ///
  /// In tr, this message translates to:
  /// **'Nakit'**
  String get payCash;

  /// No description provided for @payCreditCard.
  ///
  /// In tr, this message translates to:
  /// **'Kredi Kartı'**
  String get payCreditCard;

  /// No description provided for @payDebitCard.
  ///
  /// In tr, this message translates to:
  /// **'Banka Kartı'**
  String get payDebitCard;

  /// No description provided for @payBank.
  ///
  /// In tr, this message translates to:
  /// **'Banka Hesabı'**
  String get payBank;

  /// No description provided for @payDigital.
  ///
  /// In tr, this message translates to:
  /// **'Dijital Cüzdan'**
  String get payDigital;

  /// No description provided for @authRequired.
  ///
  /// In tr, this message translates to:
  /// **'Kimlik Doğrulama Gerekli'**
  String get authRequired;

  /// No description provided for @authDescription.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamaya erişmek için lütfen kimliğinizi doğrulayın.'**
  String get authDescription;

  /// No description provided for @retry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar Dene'**
  String get retry;

  /// No description provided for @tagline.
  ///
  /// In tr, this message translates to:
  /// **'Finansal Özgürlüğünüz'**
  String get tagline;

  /// No description provided for @selectPaymentMethodHint.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme Yöntemi Seçin veya Yazın'**
  String get selectPaymentMethodHint;

  /// No description provided for @labelCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategori'**
  String get labelCategory;

  /// No description provided for @payOther.
  ///
  /// In tr, this message translates to:
  /// **'Diğer'**
  String get payOther;

  /// No description provided for @subscriptionName.
  ///
  /// In tr, this message translates to:
  /// **'Abonelik Adı'**
  String get subscriptionName;

  /// No description provided for @subscriptionNameHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn: Netflix, Spotify'**
  String get subscriptionNameHint;

  /// No description provided for @amount.
  ///
  /// In tr, this message translates to:
  /// **'Tutar'**
  String get amount;

  /// No description provided for @dueDate.
  ///
  /// In tr, this message translates to:
  /// **'Son Ödeme Tarihi'**
  String get dueDate;

  /// No description provided for @recurringFrequency.
  ///
  /// In tr, this message translates to:
  /// **'Tekrarlama Sıklığı'**
  String get recurringFrequency;

  /// No description provided for @paymentMethod.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme Yöntemi'**
  String get paymentMethod;

  /// No description provided for @notes.
  ///
  /// In tr, this message translates to:
  /// **'Notlar'**
  String get notes;

  /// No description provided for @notesHint.
  ///
  /// In tr, this message translates to:
  /// **'Eklemek istediğiniz notlar...'**
  String get notesHint;

  /// No description provided for @platformParams.
  ///
  /// In tr, this message translates to:
  /// **'Platform Adı'**
  String get platformParams;

  /// No description provided for @platformParamsHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn: Dijital Platform'**
  String get platformParamsHint;

  /// No description provided for @ok.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get ok;

  /// No description provided for @requiredField.
  ///
  /// In tr, this message translates to:
  /// **'Bu alan zorunludur'**
  String get requiredField;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
