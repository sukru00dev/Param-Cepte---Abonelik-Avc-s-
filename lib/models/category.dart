import 'package:flutter/material.dart';
import 'package:param_cepte/l10n/app_localizations.dart';

/// Abonelik kategorileri
enum SubscriptionCategory {
  entertainment, // Eğlence (Netflix, Spotify vb.)
  bills, // Faturalar (Elektrik, Su, Doğalgaz)
  subscriptions, // Abonelikler (İnternet, Telefon)
  other, // Diğer
}

/// Kategori uzantıları
extension SubscriptionCategoryExtension on SubscriptionCategory {
  /// Kategori adı (Türkçe) - Deprecated: Use getLocalizedName(context)
  String get displayName {
    switch (this) {
      case SubscriptionCategory.entertainment:
        return 'Eğlence';
      case SubscriptionCategory.bills:
        return 'Faturalar';
      case SubscriptionCategory.subscriptions:
        return 'Abonelikler';
      case SubscriptionCategory.other:
        return 'Diğer';
    }
  }

  /// Kategori adı (Localized)
  String getLocalizedName(BuildContext context) {
    switch (this) {
      case SubscriptionCategory.entertainment:
        return AppLocalizations.of(context)!.catEntertainment;
      case SubscriptionCategory.bills:
        return AppLocalizations.of(context)!.catBills;
      case SubscriptionCategory.subscriptions:
        return AppLocalizations.of(context)!.catSubscriptions;
      case SubscriptionCategory.other:
        return AppLocalizations.of(context)!.catOther;
    }
  }

  /// Kategori ikonu
  IconData get icon {
    switch (this) {
      case SubscriptionCategory.entertainment:
        return Icons.movie_outlined;
      case SubscriptionCategory.bills:
        return Icons.receipt_long_outlined;
      case SubscriptionCategory.subscriptions:
        return Icons.subscriptions_outlined;
      case SubscriptionCategory.other:
        return Icons.more_horiz;
    }
  }

  /// Kategori renk gradientleri (Dark theme için)
  List<Color> get gradientColors {
    switch (this) {
      case SubscriptionCategory.entertainment:
        // Mor/Pembe gradient
        return [Color(0xFF9D50BB), Color(0xFFE91E63)];
      case SubscriptionCategory.bills:
        // Mavi/Turuncu gradient
        return [Color(0xFF2196F3), Color(0xFFFF9800)];
      case SubscriptionCategory.subscriptions:
        // Yeşil/Cyan gradient
        return [Color(0xFF00BCD4), Color(0xFF4CAF50)];
      case SubscriptionCategory.other:
        // Gri gradient
        return [Color(0xFF607D8B), Color(0xFF9E9E9E)];
    }
  }

  /// Ana renk
  Color get color => gradientColors.first;

  /// String'den enum'a dönüştürme
  static SubscriptionCategory fromString(String value) {
    switch (value.toLowerCase().trim()) {
      case 'entertainment':
      case 'eglence': // Türkçe karakter ihtimaline karşı
        return SubscriptionCategory.entertainment;
      case 'bills':
      case 'faturalar':
        return SubscriptionCategory.bills;
      case 'subscriptions':
      case 'abonelikler':
        return SubscriptionCategory.subscriptions;
      case 'other':
      case 'diger':
      case 'diğer':
        return SubscriptionCategory.other;
      default:
        return SubscriptionCategory.other;
    }
  }

  /// Enum'dan string'e dönüştürme
  String toStringValue() {
    return toString().split('.').last;
  }
}
