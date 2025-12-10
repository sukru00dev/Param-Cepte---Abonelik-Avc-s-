import 'package:hive/hive.dart';
import 'category.dart';
import 'currency.dart';

part 'subscription_model.g.dart';

@HiveType(typeId: 0)
class SubscriptionModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late double amount;

  @HiveField(3)
  late String currency; // TRY, USD, EUR

  @HiveField(4)
  late DateTime dueDate;

  @HiveField(5)
  late String category; // entertainment, bills, subscriptions, other

  @HiveField(6)
  late String paymentMethod;

  @HiveField(7)
  String? platform; // Netflix, Spotify vb.

  @HiveField(8)
  String? notes;

  @HiveField(9)
  late bool isPaid;

  @HiveField(10)
  late bool isRecurring;

  @HiveField(11)
  String? recurringType; // monthly, yearly, quarterly

  @HiveField(12)
  late DateTime createdAt;

  @HiveField(13)
  DateTime? paidAt;

  @HiveField(14)
  String? cancellationUrl;

  SubscriptionModel({
    required this.id,
    required this.name,
    required this.amount,
    required this.currency,
    required this.dueDate,
    required this.category,
    required this.paymentMethod,
    this.platform,
    this.notes,
    this.isPaid = false,
    this.isRecurring = true,
    this.recurringType = 'monthly',
    required this.createdAt,
    this.paidAt,
    this.cancellationUrl,
  });

  /// Kategori enum'u döndür
  SubscriptionCategory get categoryEnum =>
      SubscriptionCategoryExtension.fromString(category);

  /// Para birimi enum'u döndür
  Currency get currencyEnum => CurrencyExtension.fromString(currency);

  /// Kalan gün sayısı
  int get daysUntilDue {
    final now = DateTime.now();
    // Zaman bileşenini sıfırla (sadece tarih karşılaştırması için)
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return due.difference(today).inDays;
  }

  /// Geçmiş mi?
  bool get isOverdue {
    return daysUntilDue < 0 && !isPaid;
  }

  /// Yaklaşıyor mu? (7 gün içinde)
  bool get isUpcoming {
    return daysUntilDue >= 0 && daysUntilDue <= 7 && !isPaid;
  }

  /// Formatlanmış tutar
  String get formattedAmount {
    return currencyEnum.format(amount);
  }

  /// Formatlanmış son ödeme tarihi
  String get formattedDueDate {
    // intl paketi ile formatlama (UI tarafında locale verilmeli ama burada varsayılan)
    // Model içinde context'e erişim olmadığı için ve basitlik adına
    return '${dueDate.day.toString().padLeft(2, '0')}.${dueDate.month.toString().padLeft(2, '0')}.${dueDate.year}';
  }

  /// Kopyalama metodu
  SubscriptionModel copyWith({
    String? id,
    String? name,
    double? amount,
    String? currency,
    DateTime? dueDate,
    String? category,
    String? paymentMethod,
    String? platform,
    String? notes,
    bool? isPaid,
    bool? isRecurring,
    String? recurringType,
    DateTime? createdAt,
    DateTime? paidAt,
    String? cancellationUrl,
  }) {
    return SubscriptionModel(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      platform: platform ?? this.platform,
      notes: notes ?? this.notes,
      isPaid: isPaid ?? this.isPaid,
      isRecurring: isRecurring ?? this.isRecurring,
      recurringType: recurringType ?? this.recurringType,
      createdAt: createdAt ?? this.createdAt,
      paidAt: paidAt ?? this.paidAt,
      cancellationUrl: cancellationUrl ?? this.cancellationUrl,
    );
  }

  /// JSON'a dönüştürme
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'currency': currency,
      'dueDate': dueDate.toIso8601String(),
      'category': category,
      'paymentMethod': paymentMethod,
      'platform': platform,
      'notes': notes,
      'isPaid': isPaid,
      'isRecurring': isRecurring,
      'recurringType': recurringType,
      'createdAt': createdAt.toIso8601String(),
      'paidAt': paidAt?.toIso8601String(),
      'cancellationUrl': cancellationUrl,
    };
  }

  /// JSON'dan oluşturma
  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['id'],
      name: json['name'],
      amount: json['amount'],
      currency: json['currency'],
      dueDate: DateTime.parse(json['dueDate']),
      category: json['category'],
      paymentMethod: json['paymentMethod'],
      platform: json['platform'],
      notes: json['notes'],
      isPaid: json['isPaid'] ?? false,
      isRecurring: json['isRecurring'] ?? true,
      recurringType: json['recurringType'],
      createdAt: DateTime.parse(json['createdAt']),
      paidAt: json['paidAt'] != null ? DateTime.parse(json['paidAt']) : null,
      cancellationUrl: json['cancellationUrl'],
    );
  }
}
