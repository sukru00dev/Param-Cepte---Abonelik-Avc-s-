import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter/services.dart';
import '../viewmodels/subscription_viewmodel.dart';
import '../models/subscription_model.dart';
import '../models/category.dart';
import '../models/currency.dart';
import 'add_edit_subscription_screen.dart';
import 'subscription_detail_screen.dart';
import '../widgets/pie_chart_widget.dart';
import '../services/platform_icons_service.dart';
import '../widgets/platform_logo.dart';
import '../services/budget_service.dart';
import 'package:param_cepte/l10n/app_localizations.dart';
// AddEditSubscriptionScreen is already imported at line 9

class DashboardScreen extends StatefulWidget {
  final ValueNotifier<int>? tabNotifier;

  const DashboardScreen({super.key, this.tabNotifier});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SubscriptionViewModel>().loadSubscriptions();
    });
  }

  // Bütçe aşımı kontrolü widget'ı
  Widget _buildBudgetWarning(
    BuildContext context,
    Map<SubscriptionCategory, double> expensesByCategory,
  ) {
    return FutureBuilder<Map<String, double>>(
      future: BudgetService.getAllBudgets(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final budgets = snapshot.data!;
        final List<String> exceededCategories = [];

        expensesByCategory.forEach((category, amount) {
          if (budgets.containsKey(category.name) &&
              amount > budgets[category.name]!) {
            exceededCategories.add(category.getLocalizedName(context));
          }
        });

        if (exceededCategories.isEmpty) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.red.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.red.withValues(alpha: 0.5)),
          ),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.red),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.budgetWarningTitle,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    Text(
                      AppLocalizations.of(
                        context,
                      )!.budgetWarningMessage(exceededCategories.join(", ")),
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPieChartDialog(
    Map<SubscriptionCategory, double> expensesByCategory,
    double total,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.categoryDistribution,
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
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: PieChartWidget(expensesByCategory: expensesByCategory),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          AppLocalizations.of(context)!.dashboardTitle,
          style: GoogleFonts.poppins(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
      ),
      body: Consumer<SubscriptionViewModel>(
        builder: (context, viewModel, child) {
          final upcomingSubscriptions = viewModel.upcomingSubscriptions;
          final activeSubscriptions = viewModel.activeSubscriptions;
          final total = viewModel.totalMonthlyExpense;
          final expensesByCategory = viewModel.expensesByCategory;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Bütçe Uyarısı
                _buildBudgetWarning(context, expensesByCategory),

                // Total Monthly Expense Card - Tıklanabilir
                GestureDetector(
                  onTap: () {
                    if (expensesByCategory.isNotEmpty) {
                      _showPieChartDialog(expensesByCategory, total);
                    }
                  },
                  child: _buildTotalCard(
                    total,
                    expensesByCategory.isNotEmpty,
                    viewModel,
                  ),
                ),
                const SizedBox(height: 25),

                if (upcomingSubscriptions.isNotEmpty) ...[
                  Text(
                    AppLocalizations.of(context)!.upcomingPayments,
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 15),
                  ...upcomingSubscriptions.map(
                    (sub) => _buildSubscriptionCard(sub, context, viewModel),
                  ),
                  const SizedBox(height: 25),
                ],

                Text(
                  AppLocalizations.of(context)!.allSubscriptions,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.titleLarge?.color,
                  ),
                ),
                const SizedBox(height: 15),

                if (activeSubscriptions.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40.0),
                      child: Column(
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 80,
                            color: Theme.of(
                              context,
                            ).iconTheme.color?.withValues(alpha: 0.3),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            AppLocalizations.of(context)!.noSubscriptions,
                            style: GoogleFonts.poppins(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.color
                                  ?.withValues(alpha: 0.5),
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...activeSubscriptions.map(
                    (sub) => _buildSubscriptionCard(sub, context, viewModel),
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: _buildAnimatedFab(context),
    );
  }

  Widget _buildAnimatedFab(BuildContext context) {
    // FAB'in kendisi değil, içeriği animasyonlu.
    // Ancak tetikleyiciyi aşağıya geçirmemiz lazım.
    return _AnimatedFabContent(tabNotifier: widget.tabNotifier);
  }

  Widget _buildTotalCard(
    double total,
    bool hasData,
    SubscriptionViewModel viewModel,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2C2C2E), // Dark Gray
            Color(0xFF000000), // Black
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            spreadRadius: 2,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.thisMonth,
                style: GoogleFonts.poppins(fontSize: 16, color: Colors.white70),
              ),
              if (hasData)
                Icon(Icons.pie_chart, color: Colors.white70, size: 20),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            Currency.tryLira.format(viewModel.totalPaidMonthlyExpense),
            style: GoogleFonts.poppins(
              fontSize: 42,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          // Progress Bar (Ödenen / Toplam)
          if (hasData && total > 0) ...[
            const SizedBox(height: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: viewModel.totalPaidMonthlyExpense / total,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.green,
                    ),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${AppLocalizations.of(context)!.totalExpense}: ${Currency.tryLira.format(total)}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white60,
                  ),
                ),
              ],
            ),
          ],

          if (hasData)
            Padding(
              padding: const EdgeInsets.only(top: 15),
              child: Text(
                AppLocalizations.of(context)!.clickForCategoryDistribution,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.white60,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionCard(
    SubscriptionModel sub,
    BuildContext context,
    SubscriptionViewModel viewModel,
  ) {
    final daysLeft = sub.daysUntilDue;
    final isUrgent = daysLeft <= 3 && !sub.isPaid;
    // final color = sub.categoryEnum.color; // Unused

    // Status Icon Logic
    late IconData statusIcon;
    late Color statusColor;
    late String statusText;

    if (sub.isPaid) {
      statusIcon = Icons.check_circle;
      statusColor = Colors.blue;
      statusText = AppLocalizations.of(context)!.statusPaid;
    } else {
      if (daysLeft < 0) {
        statusIcon = Icons.warning_rounded;
        statusColor = Colors.red;
        statusText = AppLocalizations.of(context)!.statusOverdue;
      } else if (daysLeft <= 3) {
        statusIcon = Icons.access_time_filled;
        statusColor = Colors.amber;
        statusText = AppLocalizations.of(context)!.statusUpcoming;
      } else {
        statusIcon = Icons.hourglass_bottom;
        statusColor = Colors.blue;
        statusText = AppLocalizations.of(
          context,
        )!.statusDaysLeft(daysLeft.toString());
      }
    }

    return Slidable(
      key: UniqueKey(),
      startActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (_) {
              if (sub.isPaid) {
                // Zaten ödenmişse uyar
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(context)!.alreadyPaidMessage,
                    ),
                  ),
                );
                return;
              }
              viewModel.markAsPaid(sub.id);
            },
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            icon: Icons.check,
            label: AppLocalizations.of(context)!.actionPay,
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(15),
            ),
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (_) {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => AddEditSubscriptionScreen(subscription: sub),
              );
            },
            backgroundColor: const Color(0xFF424242), // Dark Grey
            foregroundColor: Colors.white,
            icon: Icons.edit,
            label: AppLocalizations.of(context)!.actionEdit,
          ),
          SlidableAction(
            onPressed: (_) {
              _showDeleteDialog(context, sub, viewModel);
            },
            backgroundColor: const Color(0xFF212121), // Darker Grey
            foregroundColor: Colors.redAccent, // Red icon for danger
            icon: Icons.delete,
            label: AppLocalizations.of(context)!.actionDelete,
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(15),
            ),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => SubscriptionDetailScreen(subscription: sub),
          );
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 15),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: isUrgent
                  ? Colors.red.withValues(alpha: 0.5)
                  : Theme.of(context).dividerColor.withValues(alpha: 0.1),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors:
                        sub.platform != null &&
                            PlatformIconsService.getPlatformByName(
                                  sub.platform!,
                                ) !=
                                null
                        ? [
                            PlatformIconsService.getPlatformByName(
                              sub.platform!,
                            )!.color,
                            PlatformIconsService.getPlatformByName(
                              sub.platform!,
                            )!.color.withValues(alpha: 0.7),
                          ]
                        : sub.categoryEnum.gradientColors,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: sub.platform != null
                      ? PlatformLogo(
                          platformName: sub.platform!,
                          size: 28,
                          fallbackIcon: sub.categoryEnum.icon,
                          fallbackColor: Colors.white,
                        )
                      : Icon(
                          sub.categoryEnum.icon,
                          color: Colors.white,
                          size: 28,
                        ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sub.name,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      sub.categoryEnum.displayName,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    sub.formattedAmount,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // YENİ UI: Status Icon + Text, Button YOK.
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: statusColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, color: statusColor, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          statusText,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    SubscriptionModel sub,
    SubscriptionViewModel viewModel,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text(
          AppLocalizations.of(context)!.deleteSubscriptionTitle,
          style: GoogleFonts.poppins(
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        content: Text(
          AppLocalizations.of(context)!.deleteSubscriptionMessage(sub.name),
          style: GoogleFonts.poppins(
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.of(context)!.cancel,
              style: GoogleFonts.poppins(
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              viewModel.deleteSubscription(sub.id);
              Navigator.pop(context);
            },
            child: Text(
              AppLocalizations.of(context)!.delete,
              style: GoogleFonts.poppins(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedFabContent extends StatefulWidget {
  final ValueNotifier<int>? tabNotifier;

  const _AnimatedFabContent({this.tabNotifier});

  @override
  State<_AnimatedFabContent> createState() => _AnimatedFabContentState();
}

class _AnimatedFabContentState extends State<_AnimatedFabContent>
    with SingleTickerProviderStateMixin {
  bool _isExtended = true;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      lowerBound: 0.0,
      upperBound: 0.1,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(_controller);

    // İlk açılış animasyonu
    _triggerAnimationSequence();

    // Tab geçişlerini dinle
    widget.tabNotifier?.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (widget.tabNotifier?.value == 0) {
      _triggerAnimationSequence();
    }
  }

  void _triggerAnimationSequence() {
    if (!mounted) return;
    setState(() {
      _isExtended = true;
    });

    // 2 saniye sonra küçült
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isExtended = false;
        });
      }
    });
  }

  @override
  void dispose() {
    widget.tabNotifier?.removeListener(_onTabChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPressDown: (_) {
        _controller.forward();
        HapticFeedback.lightImpact();
      },
      onLongPressCancel: () => _controller.reverse(),
      onLongPressUp: () => _controller.reverse(),
      onTap: () {
        HapticFeedback.selectionClick();
        _controller.forward().then((_) => _controller.reverse());
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => const AddEditSubscriptionScreen(),
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        height: 56,
        width: _isExtended ? 140 : 56,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF2C2C2E), // Dark Gray
              Color(0xFF000000), // Black
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleTransition(
              scale: _scaleAnimation,
              child: const Icon(Icons.add, color: Colors.white),
            ),
            // Animasyon sırasında taşmayı önlemek için ClipRect veya simple logic
            if (_isExtended) ...[
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  AppLocalizations.of(context)!.addNew,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  overflow: TextOverflow.fade,
                  maxLines: 1,
                  softWrap: false,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
