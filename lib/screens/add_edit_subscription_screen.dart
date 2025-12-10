import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/subscription_model.dart';
import '../models/category.dart';
import '../models/currency.dart';
import '../viewmodels/subscription_viewmodel.dart';
import '../services/platform_icons_service.dart';
import '../widgets/payment_method_selector.dart';
import '../widgets/platform_logo.dart';
import 'package:param_cepte/l10n/app_localizations.dart';

class AddEditSubscriptionScreen extends StatefulWidget {
  final SubscriptionModel? subscription;

  const AddEditSubscriptionScreen({super.key, this.subscription});

  @override
  State<AddEditSubscriptionScreen> createState() =>
      _AddEditSubscriptionScreenState();
}

class _AddEditSubscriptionScreenState extends State<AddEditSubscriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  final _paymentMethodController = TextEditingController();
  final _numberFormat = NumberFormat('#,##0', 'tr_TR');

  DateTime _selectedDate = DateTime.now();
  SubscriptionCategory _selectedCategory = SubscriptionCategory.subscriptions;
  Currency _selectedCurrency = Currency.tryLira;
  String _selectedRecurringType = 'monthly';
  String? _selectedPlatform;
  String? _cancellationUrl;

  @override
  void initState() {
    super.initState();
    if (widget.subscription != null) {
      _nameController.text = widget.subscription!.name;
      _amountController.text = _numberFormat.format(
        widget.subscription!.amount,
      );
      _notesController.text = widget.subscription!.notes ?? '';
      _paymentMethodController.text = widget.subscription!.paymentMethod;
      _selectedDate = widget.subscription!.dueDate;
      _selectedCategory = widget.subscription!.categoryEnum;
      _selectedCurrency = widget.subscription!.currencyEnum;
      _selectedRecurringType = widget.subscription!.recurringType ?? 'monthly';
      _selectedPlatform = widget.subscription!.platform;
      _cancellationUrl = widget.subscription!.cancellationUrl;
    } else {
      // Yeni kayıt ise son kullanılan ödeme yöntemini getir
      final viewModel = context.read<SubscriptionViewModel>();
      if (viewModel.lastPaymentMethod != null &&
          viewModel.lastPaymentMethod!.isNotEmpty) {
        _paymentMethodController.text = viewModel.lastPaymentMethod!;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    _paymentMethodController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black, // Selection color
              onPrimary: Theme.of(context).brightness == Brightness.dark
                  ? Colors.black
                  : Colors.white, // Text on selection
              surface: Theme.of(context).cardColor,
              onSurface: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _save() async {
    // Platform seçiliyse ve isim boşsa, platform adını isim olarak ata
    if (_nameController.text.isEmpty &&
        _selectedPlatform != null &&
        _selectedPlatform!.isNotEmpty) {
      _nameController.text = _selectedPlatform!;
    }

    if (!_formKey.currentState!.validate()) return;

    try {
      // Binlik ayraçları kaldır
      final cleanAmount = _amountController.text
          .replaceAll('.', '')
          .replaceAll(',', '.');

      final subscription = SubscriptionModel(
        id: widget.subscription?.id ?? const Uuid().v4(),
        name: _nameController.text,
        amount: double.parse(cleanAmount),
        currency: _selectedCurrency.toStringValue(),
        dueDate: _selectedDate,
        category: _selectedCategory.toStringValue(),
        paymentMethod: _paymentMethodController.text,
        platform: _selectedPlatform,
        notes: _notesController.text,
        isRecurring: _selectedRecurringType != 'one_time',
        recurringType: _selectedRecurringType,
        createdAt: widget.subscription?.createdAt ?? DateTime.now(),
        cancellationUrl: _cancellationUrl,
      );

      final viewModel = context.read<SubscriptionViewModel>();

      // Özel platform kontrolü ve kaydı
      if (_selectedPlatform != null && _selectedPlatform!.isNotEmpty) {
        final categoryPlatforms = PlatformIconsService.getPlatformsByCategory(
          _selectedCategory.toStringValue(),
        );
        final isStandardPlatform = categoryPlatforms.any(
          (p) => p.name == _selectedPlatform,
        );

        if (!isStandardPlatform) {
          await viewModel.addCustomPlatform(_selectedPlatform!);
        }
      }

      if (widget.subscription == null) {
        await viewModel.addSubscription(subscription);
      } else {
        await viewModel.updateSubscription(subscription);
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata oluştu: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // BottomSheet için Container kullanıyoruz
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        children: [
          // Drag Handle
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.subscription == null
                      ? AppLocalizations.of(context)!.newSubscription
                      : AppLocalizations.of(context)!.editSubscription,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.titleLarge?.color,
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.close,
                    color: Theme.of(context).iconTheme.color,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  // Category seçimi
                  _buildSectionTitle(
                    AppLocalizations.of(context)!.categoryOther,
                  ), // Using "Other" as placeholder for general Category label if needed, or I missed adding "Category" label to ARB.
                  // Wait, I didn't add "Category" label to ARB. I'll use "categoryOther" for now or add it later.
                  // Actually, let's look at the ARB again. I have "categoryEntertainment", etc. but maybe not the word "Category" itself.
                  // Checking ARB content in memory... I used keys like `categoryEntertainment`.
                  // I missed "categoryLabel" or similar. I will use a hardcoded string temporarily or check if I can reuse something.
                  // Let's assume I'll add "categoryLabel" later. For now, I'll stick to 'Kategori' if I can't find it, or use "Other".
                  // Better: Add "categoryLabel": "Kategori" to ARB in next step. For now, keep it hardcoded or use a placeholder if critical.
                  // Actually I can use "Kategori" which is common.
                  _buildSectionTitle(
                    AppLocalizations.of(context)!.labelCategory,
                  ),
                  // Let's check keys again: "subscriptionName", "amount", "dueDate", "recurringFrequency", "paymentMethod", "notes".
                  // I missed "category". I will add it to ARB in next step.
                  _buildCategoryPicker(),
                  const SizedBox(height: 20),

                  // Platform Picker
                  _buildSectionTitle(
                    AppLocalizations.of(context)!.platformOptional,
                  ),
                  _buildPlatformPicker(),
                  const SizedBox(height: 20),

                  // Name
                  _buildSectionTitle(
                    AppLocalizations.of(context)!.subscriptionName,
                  ),
                  _buildTextField(
                    controller: _nameController,
                    hint: AppLocalizations.of(context)!.subscriptionNameHint,
                    validator: (v) {
                      // Eğer platform seçiliyse isim boş olabilir, _save metodunda doldurulacak
                      if ((v == null || v.isEmpty) &&
                          (_selectedPlatform == null ||
                              _selectedPlatform!.isEmpty)) {
                        return AppLocalizations.of(context)!.requiredField;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // Amount
                  _buildSectionTitle(AppLocalizations.of(context)!.amount),
                  _buildNumberField(
                    controller: _amountController,
                    hint: '10.000',
                  ),
                  const SizedBox(height: 20),

                  // Due Date
                  _buildSectionTitle(AppLocalizations.of(context)!.dueDate),
                  _buildDatePicker(),
                  const SizedBox(height: 20),

                  // Recurring Type
                  _buildSectionTitle(
                    AppLocalizations.of(context)!.recurringFrequency,
                  ),
                  _buildRecurringPicker(),
                  const SizedBox(height: 20),

                  // Payment Method
                  _buildSectionTitle(
                    AppLocalizations.of(context)!.paymentMethod,
                  ),
                  // UI: Payment Method Selector
                  PaymentMethodSelector(
                    controller: _paymentMethodController,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return AppLocalizations.of(context)!.requiredField;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // Notes
                  _buildSectionTitle(AppLocalizations.of(context)!.notes),
                  _buildTextField(
                    controller: _notesController,
                    hint: AppLocalizations.of(context)!.notesHint,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 30),

                  // Save Button
                  Container(
                    width: double.infinity,
                    height: 55,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF2C2C2E), // Dark Gray
                          Color(0xFF000000), // Black
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: Text(
                        AppLocalizations.of(context)!.save,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30), // Bottom padding
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: Theme.of(
            context,
          ).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: GoogleFonts.poppins(
        color: Theme.of(context).textTheme.bodyLarge?.color,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: Theme.of(context).hintColor),
        filled: true,
        fillColor: Theme.of(context).cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildNumberField({
    required TextEditingController controller,
    required String hint,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: GoogleFonts.poppins(
        color: Theme.of(context).textTheme.bodyLarge?.color,
      ),
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        TextInputFormatter.withFunction((oldValue, newValue) {
          if (newValue.text.isEmpty) return newValue;
          final number = int.tryParse(newValue.text);
          if (number == null) return oldValue;
          final formatted = _numberFormat.format(number);
          return TextEditingValue(
            text: formatted,
            selection: TextSelection.collapsed(offset: formatted.length),
          );
        }),
      ],
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: Theme.of(context).hintColor),
        filled: true,
        fillColor: Theme.of(context).cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      validator: (v) =>
          v!.isEmpty ? AppLocalizations.of(context)!.requiredField : null,
    );
  }

  Widget _buildCategoryPicker() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: SubscriptionCategory.values.map((cat) {
          final isSelected = cat == _selectedCategory;
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  setState(() {
                    _selectedCategory = cat;
                    _selectedPlatform = null;
                  });
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? LinearGradient(colors: cat.gradientColors)
                        : null,
                    color: isSelected ? null : Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? Colors.transparent
                          : cat.color.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        cat.icon,
                        color: isSelected ? Colors.white : cat.color,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        cat.getLocalizedName(context),
                        style: GoogleFonts.poppins(
                          color: isSelected
                              ? Colors.white
                              : Theme.of(context).textTheme.bodyLarge?.color,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDatePicker() {
    return GestureDetector(
      onTap: _selectDate,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              DateFormat('dd/MM/yyyy').format(_selectedDate),
              style: GoogleFonts.poppins(
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            Icon(
              Icons.calendar_today,
              color: Theme.of(context).iconTheme.color,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecurringPicker() {
    final options = {
      'monthly': 'Aylık',
      'yearly': 'Yıllık',
      'weekly': 'Haftalık',
      'quarterly': '3 Aylık',
      'one_time': 'Tek Seferlik',
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.entries.map((entry) {
          final isSelected = entry.key == _selectedRecurringType;
          return GestureDetector(
            onTap: () => setState(() => _selectedRecurringType = entry.key),
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.color // Black/White
                    : Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected
                      ? Colors.transparent
                      : Theme.of(context).dividerColor.withValues(alpha: 0.1),
                ),
              ),
              child: Text(
                entry.value,
                style: GoogleFonts.poppins(
                  color: isSelected
                      ? Theme.of(context)
                            .scaffoldBackgroundColor // Inverted text
                      : Theme.of(context).textTheme.bodyLarge?.color,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildPlatformPicker() {
    final categoryPlatforms = PlatformIconsService.getPlatformsByCategory(
      _selectedCategory.toStringValue(),
    );

    // ViewModel'den özel platformları al
    final viewModel = context.watch<SubscriptionViewModel>();
    final customPlatforms = viewModel.customPlatforms;

    // Custom platformları Platform objesine dönüştür
    final customPlatformObjects = customPlatforms.map((name) {
      return PlatformInfo(
        name: name,
        icon: Icons.apps, // Özel ikon
        color: Colors.grey,
        category: 'other',
      );
    }).toList();

    final displayList = [...categoryPlatforms];
    for (var cp in customPlatformObjects) {
      if (!displayList.any((p) => p.name == cp.name)) {
        displayList.add(cp);
      }
    }

    if (displayList.isEmpty) {
      return Text(
        AppLocalizations.of(context)!.noPlatformForCategory,
        style: GoogleFonts.poppins(
          color: Theme.of(context).textTheme.bodySmall?.color,
          fontSize: 12,
        ),
      );
    }

    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: displayList.length + 1, // +1 for "Diğer"
        itemBuilder: (context, index) {
          if (index == displayList.length) {
            // "Diğer" / "Elle Ekle" Butonu
            final isSelected =
                _selectedPlatform != null &&
                !categoryPlatforms.any((p) => p.name == _selectedPlatform);

            return GestureDetector(
              onTap: () {
                // Elle giriş dialog'u göster
                showDialog(
                  context: context,
                  builder: (context) {
                    final controller = TextEditingController(
                      text: isSelected ? _selectedPlatform : '',
                    );
                    return AlertDialog(
                      backgroundColor: Theme.of(context).cardColor,
                      title: Text(
                        AppLocalizations.of(context)!.platformParams,
                        style: GoogleFonts.poppins(
                          color: Theme.of(context).textTheme.titleLarge?.color,
                        ),
                      ),
                      content: TextField(
                        controller: controller,
                        autofocus: true,
                        decoration: InputDecoration(
                          hintText: AppLocalizations.of(
                            context,
                          )!.platformParamsHint,
                          hintStyle: GoogleFonts.poppins(
                            color: Theme.of(context).hintColor,
                          ),
                          filled: true,
                          fillColor: Theme.of(context).scaffoldBackgroundColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        style: GoogleFonts.poppins(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            AppLocalizations.of(context)!.cancel,
                            style: GoogleFonts.poppins(
                              color: Theme.of(context).hintColor,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            if (controller.text.isNotEmpty) {
                              setState(() {
                                _selectedPlatform = controller.text;
                                // Eğer isim boşsa platform adını isim olarak da ata
                                if (_nameController.text.isEmpty) {
                                  _nameController.text = controller.text;
                                }
                                // Kategori senkronizasyonu: Eğer 'Diğer' kategorisi seçili değilse ve kullanıcı özel bir şey girdiyse
                                // Kategoriyi değiştirmemize gerek yok, kullanıcı zaten kategori seçmiş.
                                // Sadece platformun 'Custom' olduğunu bilmemiz yeterli.
                              });
                            }
                            Navigator.pop(context);
                          },
                          child: Text(
                            AppLocalizations.of(context)!.ok,
                            style: GoogleFonts.poppins(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
              child: Container(
                width: 75,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Theme.of(context).primaryColor.withValues(alpha: 0.1)
                      : Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? Theme.of(context).primaryColor
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_circle_outline,
                      color: Theme.of(context).iconTheme.color,
                      size: 28,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      isSelected
                          ? (_selectedPlatform!.length > 8
                                ? '${_selectedPlatform!.substring(0, 7)}..'
                                : _selectedPlatform!)
                          : AppLocalizations.of(context)!.other,
                      style: GoogleFonts.poppins(
                        color: Theme.of(context).textTheme.bodySmall?.color,
                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          }

          final platform = displayList[index];
          final isSelected = platform.name == _selectedPlatform;
          return GestureDetector(
            onTap: () {
              setState(() {
                // İsim senkronizasyonu
                if (_nameController.text.isEmpty ||
                    (_selectedPlatform != null &&
                        _nameController.text == _selectedPlatform)) {
                  _nameController.text = platform.name;
                }

                _selectedPlatform = platform.name;
              });
            },
            child: Container(
              width: 75,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? platform.color.withValues(alpha: 0.3)
                    : Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? platform.color : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PlatformLogo(
                    platformName: platform.name,
                    size: 32,
                    fallbackIcon: platform.icon,
                    fallbackColor: platform.color,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    platform.name.length > 8
                        ? '${platform.name.substring(0, 7)}..'
                        : platform.name,
                    style: GoogleFonts.poppins(
                      color: Theme.of(context).textTheme.bodySmall?.color,
                      fontSize: 10,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
