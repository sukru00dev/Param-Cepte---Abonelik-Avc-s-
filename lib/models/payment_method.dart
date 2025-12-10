import 'package:flutter/material.dart';

enum PaymentType { bank, card, cash, digitalWallet, other }

class PaymentMethod {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final PaymentType type;
  final bool isDefault;

  const PaymentMethod({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.type = PaymentType.other,
    this.isDefault = false,
  });

  // Helper to create a copy
  PaymentMethod copyWith({
    String? id,
    String? name,
    IconData? icon,
    Color? color,
    PaymentType? type,
    bool? isDefault,
  }) {
    return PaymentMethod(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      type: type ?? this.type,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
