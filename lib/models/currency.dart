import 'package:intl/intl.dart';

/// Para birimleri
enum Currency {
  tryLira, // Türk Lirası (₺)
  usd, // Amerikan Doları ($)
  eur, // Euro (€)
}

/// Para birimi uzantıları
extension CurrencyExtension on Currency {
  /// Para birimi sembolü
  String get symbol {
    switch (this) {
      case Currency.tryLira:
        return '₺';
      case Currency.usd:
        return '\$';
      case Currency.eur:
        return '€';
    }
  }

  /// Para birimi kodu
  String get code {
    switch (this) {
      case Currency.tryLira:
        return 'TRY';
      case Currency.usd:
        return 'USD';
      case Currency.eur:
        return 'EUR';
    }
  }

  /// Para birimi tam adı
  String get displayName {
    switch (this) {
      case Currency.tryLira:
        return 'Türk Lirası';
      case Currency.usd:
        return 'Amerikan Doları';
      case Currency.eur:
        return 'Euro';
    }
  }

  /// String'den enum'a dönüştürme
  static Currency fromString(String value) {
    switch (value) {
      case 'tryLira':
      case 'TRY':
        return Currency.tryLira;
      case 'usd':
      case 'USD':
        return Currency.usd;
      case 'eur':
      case 'EUR':
        return Currency.eur;
      default:
        return Currency.tryLira; // Default TL
    }
  }

  /// Enum'dan string'e dönüştürme
  String toStringValue() {
    return toString().split('.').last;
  }

  /// Tutar formatla
  String format(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'tr_TR',
      symbol: symbol,
      decimalDigits: 2,
    );
    return formatter.format(amount);
  }
}
