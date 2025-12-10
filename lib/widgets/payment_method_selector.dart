import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../viewmodels/subscription_viewmodel.dart';
import '../services/payment_service.dart';
import '../models/payment_method.dart';
import 'package:param_cepte/l10n/app_localizations.dart';

class PaymentMethodSelector extends StatefulWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;

  const PaymentMethodSelector({
    super.key,
    required this.controller,
    this.validator,
  });

  @override
  State<PaymentMethodSelector> createState() => _PaymentMethodSelectorState();
}

class _PaymentMethodSelectorState extends State<PaymentMethodSelector> {
  @override
  Widget build(BuildContext context) {
    final allMethods = PaymentService.getAllMethods();

    final recentMethods = context.select<SubscriptionViewModel, List<String>>(
      (vm) => vm.recentPaymentMethods,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: widget.controller,
          style: GoogleFonts.poppins(
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context)!.selectPaymentMethodHint,
            hintStyle: GoogleFonts.poppins(color: Theme.of(context).hintColor),
            filled: true,
            fillColor: Theme.of(context).cardColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            prefixIcon: Icon(
              Icons.payment,
              color: Theme.of(context).iconTheme.color,
            ),
          ),
          validator: widget.validator,
        ),
        const SizedBox(height: 15),
        SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              // Önce son kullanılanlar
              ...recentMethods.map((method) {
                // Bilinen metod mu kontrol et
                final knownMethod = allMethods.firstWhere(
                  (m) => m.name == method,
                  orElse: () => PaymentMethod(
                    id: 'manual_$method',
                    name: method,
                    icon: Icons.history,
                    color: Colors.grey,
                    type: PaymentType.other,
                  ),
                );
                return _buildChip(
                  knownMethod.name,
                  knownMethod.icon,
                  knownMethod.color,
                );
              }),
              // Sonra diğerleri (son kullanılanlarda olmayanlar)
              ...allMethods
                  .where((m) => !recentMethods.contains(m.name))
                  .map(
                    (method) => _buildChip(
                      _getLocalizedName(context, method),
                      method.icon,
                      method.color,
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChip(String label, IconData icon, Color? color) {
    final isSelected = widget.controller.text == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        avatar: Icon(icon, size: 16, color: isSelected ? Colors.white : color),
        label: Text(
          label,
          style: GoogleFonts.poppins(
            color: isSelected
                ? Colors.white
                : Theme.of(context).textTheme.bodyLarge?.color,
            fontSize: 12,
          ),
        ),
        backgroundColor: isSelected
            ? Theme.of(context).primaryColor
            : Theme.of(context).cardColor,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onPressed: () {
          setState(() {
            widget.controller.text = label;
          });
        },
      ),
    );
  }

  String _getLocalizedName(BuildContext context, PaymentMethod method) {
    switch (method.id) {
      case 'cash':
        return AppLocalizations.of(context)!.payCash;
      case 'credit_card':
        return AppLocalizations.of(context)!.payCreditCard;
      case 'debit_card':
        return AppLocalizations.of(context)!.payDebitCard;
      case 'other':
        return AppLocalizations.of(context)!.payOther;
      default:
        return method.name;
    }
  }
}
