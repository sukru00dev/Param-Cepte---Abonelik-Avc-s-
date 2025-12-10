import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../viewmodels/subscription_viewmodel.dart';
import '../models/subscription_model.dart';
import '../models/category.dart';
import '../models/currency.dart';
import 'add_edit_subscription_screen.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:param_cepte/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          AppLocalizations.of(context)!.statisticsTitle,
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        iconTheme: IconThemeData(color: Theme.of(context).iconTheme.color),
      ),
      body: Consumer<SubscriptionViewModel>(
        builder: (context, viewModel, child) {
          final allSubscriptions = viewModel.allSubscriptions;

          if (allSubscriptions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.analytics_outlined,
                    size: 80,
                    color: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.color?.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    AppLocalizations.of(context)!.noData,
                    style: GoogleFonts.poppins(
                      color: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.color?.withValues(alpha: 0.5),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          }

          // Abonelikleri isme göre grupla
          final Map<String, List<SubscriptionModel>> groupedByName = {};
          for (var sub in allSubscriptions) {
            groupedByName.putIfAbsent(sub.name, () => []);
            groupedByName[sub.name]!.add(sub);
          }

          // İstatistikleri hesapla
          final stats = groupedByName.entries.map((entry) {
            final subscriptions = entry.value;
            final paidOnes = subscriptions.where((s) => s.isPaid).toList();
            final totalPayments = paidOnes.length;
            final totalAmount = paidOnes.fold<double>(
              0.0,
              (sum, s) => sum + s.amount,
            );
            final averageAmount = totalPayments > 0
                ? totalAmount / totalPayments
                : 0.0;
            final firstSub = subscriptions.first;

            return {
              'name': entry.key,
              'subscription': firstSub,
              'totalPayments': totalPayments,
              'totalAmount': totalAmount,
              'averageAmount': averageAmount,
              'currency': firstSub.currencyEnum.symbol,
              'firstPayment': paidOnes.isNotEmpty
                  ? paidOnes
                        .reduce(
                          (a, b) => a.createdAt.isBefore(b.createdAt) ? a : b,
                        )
                        .createdAt
                  : null,
              'lastPayment': paidOnes.isNotEmpty
                  ? paidOnes
                        .reduce((a, b) => a.paidAt!.isAfter(b.paidAt!) ? a : b)
                        .paidAt
                  : null,
            };
          }).toList();

          // Toplam tutara göre sırala
          stats.sort(
            (a, b) => (b['totalAmount'] as double).compareTo(
              a['totalAmount'] as double,
            ),
          );

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Özet Kart
              _buildSummaryCard(
                context,
                allSubscriptions.where((s) => s.isPaid).length,
                allSubscriptions
                    .where((s) => s.isPaid)
                    .fold<double>(0, (sum, s) => sum + s.amount),
              ),
              const SizedBox(height: 25),

              // Aylık Tahmin Grafiği (Bar Chart)
              Text(
                AppLocalizations.of(context)!.statisticsMotto,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.titleLarge?.color,
                ),
              ),
              const SizedBox(height: 15),
              _buildBarChart(context, viewModel),
              const SizedBox(height: 25),

              Text(
                AppLocalizations.of(context)!.subscriptionDetails,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.titleLarge?.color,
                ),
              ),
              const SizedBox(height: 15),

              ...stats.map((stat) => _buildStatCard(context, stat, viewModel)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    int totalPayments,
    double totalAmount,
  ) {
    return Container(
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
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$totalPayments',
                        style: GoogleFonts.poppins(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Text(
                      AppLocalizations.of(context)!.totalPayments,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(width: 2, height: 50, color: Colors.white30),
              Expanded(
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        Currency.tryLira.format(totalAmount),
                        style: GoogleFonts.poppins(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Text(
                      AppLocalizations.of(context)!.totalAmount,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    Map<String, dynamic> stat,
    SubscriptionViewModel viewModel,
  ) {
    final sub = stat['subscription'] as SubscriptionModel;
    final name = stat['name'] as String;

    // Aktif veya en son aboneliği bul
    final allSubs = viewModel.allSubscriptions
        .where((s) => s.name == name)
        .toList();
    final activeSub = allSubs.firstWhere(
      (s) => !s.isPaid,
      orElse: () =>
          allSubs.reduce((a, b) => a.dueDate.isAfter(b.dueDate) ? a : b),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(
                      context,
                    ).dividerColor.withValues(alpha: 0.1),
                  ),
                ),
                child: Icon(
                  sub.categoryEnum.icon,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  size: 28,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.titleLarge?.color,
                      ),
                    ),
                    Text(
                      sub.categoryEnum.getLocalizedName(context),
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          // Aksiyon Butonları
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Ödeme Ekle Butonu
              _buildActionButton(
                context,
                icon: Icons.payment,
                label: AppLocalizations.of(context)!.pay,
                color: Colors.green,
                onTap: () {
                  viewModel.markAsPaid(activeSub.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(context)!.markedAsPaid(name),
                      ),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
              ),
              const SizedBox(width: 10),
              // Düzenle Butonu
              _buildActionButton(
                context,
                icon: Icons.edit,
                label: AppLocalizations.of(context)!.editSubscription,
                color: Colors.blue,
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) =>
                        AddEditSubscriptionScreen(subscription: activeSub),
                  );
                },
              ),
              const SizedBox(width: 10),
              // Sil Butonu
              _buildActionButton(
                context,
                icon: Icons.delete,
                label: AppLocalizations.of(context)!.delete,
                color: Colors.red,
                onTap: () {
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
                        AppLocalizations.of(
                          context,
                        )!.deleteSubscriptionConfirm(name),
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
                              color: Theme.of(
                                context,
                              ).textTheme.bodySmall?.color,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            viewModel.deleteSubscription(activeSub.id);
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
                },
              ),
            ],
          ),
          const SizedBox(height: 20),

          // İstatistikler
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  context,
                  AppLocalizations.of(context)!.paymentCount,
                  '${stat['totalPayments']}',
                  Icons.payment,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatItem(
                  context,
                  AppLocalizations.of(context)!.totalExpense,
                  Currency.tryLira.format(stat['totalAmount'] as double),
                  Icons.attach_money,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  context,
                  AppLocalizations.of(context)!.average,
                  Currency.tryLira.format(stat['averageAmount'] as double),
                  Icons.trending_up,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatItem(
                  context,
                  AppLocalizations.of(context)!.lastPayment,
                  stat['lastPayment'] != null
                      ? _formatDate(context, stat['lastPayment'] as DateTime)
                      : AppLocalizations.of(context)!.none,
                  Icons.calendar_today,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: Theme.of(
                  context,
                ).textTheme.bodyMedium?.color?.withValues(alpha: 0.5),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.color?.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart(BuildContext context, SubscriptionViewModel viewModel) {
    // Gelecek 6 ayın verilerini hesapla
    final now = DateTime.now();
    final List<Map<String, dynamic>> monthlyData = [];

    for (int i = 0; i < 6; i++) {
      // Ayı belirle (Şu anki ay dahil veya gelecek ay? Şu anki ay dahil olsun)
      final targetDate = DateTime(now.year, now.month + i, 1);
      final monthName = _formatMonthOnly(context, targetDate);

      double totalAmount = 0;

      // Basit Projeksiyon Mantığı
      for (var sub in viewModel.activeSubscriptions) {
        // Kur hesabı (hepsi TL varsayalım veya çevirelim, şimdilik direkt topluyoruz)
        // Gerçekçi hesaplama:
        final rType = sub.recurringType ?? 'monthly';

        if (rType == 'monthly') {
          totalAmount += sub.amount;
        } else if (rType == 'weekly') {
          totalAmount += sub.amount * 4;
        } else if (rType == 'yearly') {
          if (sub.createdAt.month == targetDate.month) {
            totalAmount += sub.amount;
          }
        } else if (rType == 'quarterly') {
          final monthDiff =
              (targetDate.year - sub.createdAt.year) * 12 +
              (targetDate.month - sub.createdAt.month);
          if (monthDiff % 3 == 0) {
            totalAmount += sub.amount;
          }
        } else if (rType == 'one_time') {
          if (sub.dueDate.year == targetDate.year &&
              sub.dueDate.month == targetDate.month) {
            totalAmount += sub.amount;
          }
        }
      }

      monthlyData.add({'month': monthName, 'amount': totalAmount, 'index': i});
    }

    // Grafik Rengi
    final barColor = Theme.of(context).primaryColor;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
          width: 1,
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).cardColor,
            Theme.of(context).cardColor.withValues(alpha: 0.8),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            spreadRadius: 2,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 1.5,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY:
                    monthlyData
                        .map((e) => e['amount'] as double)
                        .reduce((a, b) => a > b ? a : b) *
                    1.2, // Biraz boşluk bırak
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (group) => Colors.black87,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        '${Currency.tryLira.symbol}${rod.toY.toStringAsFixed(0)}',
                        GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < monthlyData.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              monthlyData[index]['month'],
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.color,
                              ),
                            ),
                          );
                        }
                        return const Text('');
                      },
                      reservedSize: 30,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: monthlyData.map((data) {
                  return BarChartGroupData(
                    x: data['index'],
                    barRods: [
                      BarChartRodData(
                        toY: data['amount'],
                        color: barColor,
                        width: 16,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY:
                              monthlyData
                                  .map((e) => e['amount'] as double)
                                  .reduce((a, b) => a > b ? a : b) *
                              1.2,
                          color: Theme.of(
                            context,
                          ).dividerColor.withValues(alpha: 0.05),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatMonthOnly(BuildContext context, DateTime date) {
    return DateFormat.MMM(
      Localizations.localeOf(context).toString(),
    ).format(date);
  }

  String _formatDate(BuildContext context, DateTime date) {
    return DateFormat.MMMd(
      Localizations.localeOf(context).toString(),
    ).format(date);
  }
}
