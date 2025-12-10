import 'package:flutter/material.dart';
import '../models/payment_method.dart';

class PaymentService {
  static final List<PaymentMethod> _methods = [
    // Nakit
    const PaymentMethod(
      id: 'cash',
      name: 'Nakit',
      icon: Icons.money,
      color: Colors.green,
      type: PaymentType.cash,
    ),

    // Kartlar
    const PaymentMethod(
      id: 'credit_card',
      name: 'Kredi Kartı',
      icon: Icons.credit_card,
      color: Colors.blue,
      type: PaymentType.card,
    ),
    const PaymentMethod(
      id: 'debit_card',
      name: 'Banka Kartı',
      icon: Icons.credit_card,
      color: Colors.orange,
      type: PaymentType.card,
    ),

    // Bankalar
    const PaymentMethod(
      id: 'garanti',
      name: 'Garanti BBVA',
      icon: Icons.account_balance, // Logolar eklenebilir, şimdilik icon
      color: Color(0xFF005F35), // Garanti Yeşili
      type: PaymentType.bank,
    ),
    const PaymentMethod(
      id: 'isbank',
      name: 'İş Bankası',
      icon: Icons.account_balance,
      color: Color(0xFF1F4E98), // İş Bankası Mavisi
      type: PaymentType.bank,
    ),
    const PaymentMethod(
      id: 'akbank',
      name: 'Akbank',
      icon: Icons.account_balance,
      color: Color(0xFFE20613), // Akbank Kırmızısı
      type: PaymentType.bank,
    ),
    const PaymentMethod(
      id: 'yapikredi',
      name: 'Yapı Kredi',
      icon: Icons.account_balance,
      color: Color(0xFF004990), // Yapı Kredi Mavisi
      type: PaymentType.bank,
    ),
    const PaymentMethod(
      id: 'ziraat',
      name: 'Ziraat Bankası',
      icon: Icons.account_balance,
      color: Color(0xFFE3051B), // Ziraat Kırmızısı
      type: PaymentType.bank,
    ),
    const PaymentMethod(
      id: 'vakifbank',
      name: 'VakıfBank',
      icon: Icons.account_balance,
      color: Color(0xFFFFC400), // VakıfBank Sarısı
      type: PaymentType.bank,
    ),
    const PaymentMethod(
      id: 'halkbank',
      name: 'Halkbank',
      icon: Icons.account_balance,
      color: Color(0xFF0099D8), // Halkbank Mavisi
      type: PaymentType.bank,
    ),
    const PaymentMethod(
      id: 'qnb',
      name: 'QNB Finansbank',
      icon: Icons.account_balance,
      color: Color(0xFF861F41), // QNB Bordo
      type: PaymentType.bank,
    ),
    const PaymentMethod(
      id: 'denizbank',
      name: 'DenizBank',
      icon: Icons.account_balance,
      color: Color(0xFF004F9F), // DenizBank Mavisi
      type: PaymentType.bank,
    ),
    const PaymentMethod(
      id: 'teb',
      name: 'TEB',
      icon: Icons.account_balance,
      color: Color(0xFF009639), // TEB Yeşili
      type: PaymentType.bank,
    ),
    const PaymentMethod(
      id: 'kuveytturk',
      name: 'Kuveyt Türk',
      icon: Icons.account_balance,
      color: Color(0xFF128E4D), // Kuveyt Türk Yeşili
      type: PaymentType.bank,
    ),

    // Dijital Cüzdanlar
    const PaymentMethod(
      id: 'papara',
      name: 'Papara',
      icon: Icons.payment,
      color: Color(0xFFE91E63), // Papara Pembesi
      type: PaymentType.digitalWallet,
    ),
    const PaymentMethod(
      id: 'ininal',
      name: 'İninal',
      icon: Icons.payment,
      color: Color(0xFF333333), // İninal Siyahı
      type: PaymentType.digitalWallet,
    ),
    const PaymentMethod(
      id: 'paycell',
      name: 'Paycell',
      icon: Icons.payment,
      color: Color(0xFF0047BA), // Paycell Mavisi
      type: PaymentType.digitalWallet,
    ),
    const PaymentMethod(
      id: 'tosla',
      name: 'Tosla',
      icon: Icons.payment,
      color: Color(0xFF00C1D5), // Tosla Turkuazı
      type: PaymentType.digitalWallet,
    ),
  ];

  /// Tüm ödeme yöntemlerini getir
  static List<PaymentMethod> getAllMethods() {
    return _methods;
  }

  /// İsme göre ödeme yöntemi bul (Eski kayıtlar için uyumluluk)
  static PaymentMethod? getMethodByName(String name) {
    try {
      return _methods.firstWhere(
        (m) => m.name.toLowerCase() == name.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  /// Varsayılan ödeme yöntemi
  static PaymentMethod get defaultMethod {
    return _methods.firstWhere((m) => m.id == 'cash');
  }

  /// Diğer seçeneği için
  static PaymentMethod get otherMethod {
    return const PaymentMethod(
      id: 'other',
      name: 'Diğer',
      icon: Icons.more_horiz,
      color: Colors.grey,
      type: PaymentType.other,
    );
  }
}
