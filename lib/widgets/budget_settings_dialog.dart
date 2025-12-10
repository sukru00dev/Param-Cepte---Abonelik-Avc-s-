import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:param_cepte/l10n/app_localizations.dart';
import '../models/category.dart';
import '../services/budget_service.dart';
import '../models/currency.dart';

class BudgetSettingsDialog extends StatefulWidget {
  const BudgetSettingsDialog({super.key});

  @override
  State<BudgetSettingsDialog> createState() => _BudgetSettingsDialogState();
}

class _BudgetSettingsDialogState extends State<BudgetSettingsDialog> {
  Map<String, double> _budgets = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBudgets();
  }

  Future<void> _loadBudgets() async {
    final budgets = await BudgetService.getAllBudgets();
    if (mounted) {
      setState(() {
        _budgets = budgets;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Theme.of(context).cardColor,
      title: Text(
        AppLocalizations.of(context)!.budgetSettings,
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).textTheme.titleLarge?.color,
        ),
      ),
      content: _isLoading
          ? const SizedBox(
              height: 100,
              child: Center(child: CircularProgressIndicator()),
            )
          : SizedBox(
              width: double.maxFinite,
              child: ListView(
                shrinkWrap: true,
                children: [
                  Text(
                    AppLocalizations.of(context)!.budgetDescription,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ...SubscriptionCategory.values.map((category) {
                    final catKey = category.name; // e.g. entertainment
                    final currentLimit = _budgets[catKey] ?? 0;

                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: category.color.withValues(alpha: 0.2),
                        child: Icon(
                          category.icon,
                          color: category.color,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        category.getLocalizedName(context),
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        currentLimit > 0
                            ? AppLocalizations.of(context)!.limitDisplay(
                                '${Currency.tryLira.symbol}${currentLimit.toStringAsFixed(0)}',
                              )
                            : AppLocalizations.of(context)!.noLimit,
                        style: GoogleFonts.poppins(fontSize: 12),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit, size: 20),
                        onPressed: () =>
                            _showEditDialog(category, currentLimit),
                      ),
                    );
                  }),
                ],
              ),
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            AppLocalizations.of(context)!.close,
            style: GoogleFonts.poppins(),
          ),
        ),
      ],
    );
  }

  void _showEditDialog(SubscriptionCategory category, double currentLimit) {
    final controller = TextEditingController(
      text: currentLimit > 0 ? currentLimit.toStringAsFixed(0) : '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text(
          AppLocalizations.of(
            context,
          )!.categoryLimit(category.getLocalizedName(context)),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context)!.enterAmountHint,
            suffixText: Currency.tryLira.symbol,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              // Sil
              await BudgetService.removeBudget(category.name);
              await _loadBudgets();
              if (!mounted) return;
              Navigator.of(context).pop();
            },
            child: Text(
              AppLocalizations.of(context)!.reset,
              style: GoogleFonts.poppins(color: Colors.red),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
            ),
            onPressed: () async {
              final val = double.tryParse(controller.text);
              if (val != null && val > 0) {
                await BudgetService.setBudget(category.name, val);
              } else {
                await BudgetService.removeBudget(category.name);
              }
              await _loadBudgets();
              if (!mounted) return;
              Navigator.of(context).pop();
            },
            child: Text(
              AppLocalizations.of(context)!.save,
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
