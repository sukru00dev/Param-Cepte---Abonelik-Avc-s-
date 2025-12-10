import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../viewmodels/subscription_viewmodel.dart';
import '../models/subscription_model.dart';
import '../models/category.dart';
import '../services/platform_icons_service.dart';
import '../widgets/platform_logo.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Geçmiş Ödemeler',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Consumer<SubscriptionViewModel>(
        builder: (context, viewModel, child) {
          final paidSubscriptions = viewModel.paidSubscriptions;

          if (paidSubscriptions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.white30),
                  const SizedBox(height: 20),
                  Text(
                    'Henüz ödeme geçmişi yok',
                    style: GoogleFonts.poppins(
                      color: Colors.white54,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          }

          // Ay bazlı gruplandırma
          final groupedByMonth = <String, List<SubscriptionModel>>{};
          for (var sub in paidSubscriptions) {
            final monthKey = '${sub.paidAt!.month}/${sub.paidAt!.year}';
            groupedByMonth.putIfAbsent(monthKey, () => []);
            groupedByMonth[monthKey]!.add(sub);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: groupedByMonth.length,
            itemBuilder: (context, index) {
              final monthKey = groupedByMonth.keys.elementAt(index);
              final subscriptions = groupedByMonth[monthKey]!;
              final total = subscriptions.fold<double>(
                0,
                (sum, sub) => sum + sub.amount,
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _getMonthName(monthKey),
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '₺${total.toStringAsFixed(2)}',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFE91E63),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...subscriptions.map((sub) => _buildHistoryCard(sub)),
                  const SizedBox(height: 20),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildHistoryCard(SubscriptionModel sub) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color(0xFF16213E),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.green.withValues(alpha: 0.3),
          width: 2,
        ),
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
                        PlatformIconsService.getPlatformByName(sub.platform!) !=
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
                  : Icon(sub.categoryEnum.icon, color: Colors.white, size: 28),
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
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Ödendi: ${_formatDate(sub.paidAt!)}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white54,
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
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, size: 14, color: Colors.green),
                    const SizedBox(width: 5),
                    Text(
                      'Ödendi',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.green,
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
    );
  }

  String _getMonthName(String monthKey) {
    final parts = monthKey.split('/');
    final month = int.parse(parts[0]);
    final year = parts[1];

    const months = [
      '',
      'Ocak',
      'Şubat',
      'Mart',
      'Nisan',
      'Mayıs',
      'Haziran',
      'Temmuz',
      'Ağustos',
      'Eylül',
      'Ekim',
      'Kasım',
      'Aralık',
    ];

    return '${months[month]} $year';
  }

  String _formatDate(DateTime date) {
    const months = [
      '',
      'Oca',
      'Şub',
      'Mar',
      'Nis',
      'May',
      'Haz',
      'Tem',
      'Ağu',
      'Eyl',
      'Eki',
      'Kas',
      'Ara',
    ];
    return '${date.day} ${months[date.month]} ${date.year}';
  }
}
