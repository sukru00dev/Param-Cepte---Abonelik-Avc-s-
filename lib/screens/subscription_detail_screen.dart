import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../viewmodels/subscription_viewmodel.dart';
import '../models/subscription_model.dart';
import '../models/category.dart';
import '../models/currency.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/platform_logo.dart';

class SubscriptionDetailScreen extends StatelessWidget {
  final SubscriptionModel subscription;

  const SubscriptionDetailScreen({super.key, required this.subscription});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // İçeriğe göre boyutlan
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
                  'Abonelik Detayı',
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
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Icon Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: subscription.categoryEnum.gradientColors,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          subscription.categoryEnum.icon,
                          size: 80,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 15),
                        Text(
                          subscription.name,
                          style: GoogleFonts.poppins(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          subscription.formattedAmount,
                          style: GoogleFonts.poppins(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),

                  // Details
                  _buildDetailCard(
                    context,
                    'Kategori',
                    subscription.categoryEnum.displayName,
                    Icons.category,
                  ),
                  _buildDetailCard(
                    context,
                    'Son Ödeme Tarihi',
                    subscription.formattedDueDate,
                    Icons.calendar_today,
                  ),
                  _buildDetailCard(
                    context,
                    'Kalan Gün',
                    '${subscription.daysUntilDue} gün',
                    Icons.access_time,
                  ),
                  _buildDetailCard(
                    context,
                    'Para Birimi',
                    subscription.currencyEnum.displayName,
                    Icons.attach_money,
                  ),
                  _buildDetailCard(
                    context,
                    'Tekrarlama',
                    _getRecurringText(subscription.recurringType),
                    Icons.repeat,
                  ),
                  _buildDetailCard(
                    context,
                    'Ödeme Yöntemi',
                    subscription.paymentMethod,
                    Icons.payment,
                  ),

                  if (subscription.platform != null)
                    _buildDetailCard(
                      context,
                      'Platform',
                      subscription.platform!,
                      // Burada icon yerine null veriyoruz çünkü customWidget kullanacağız (Eğer _buildDetailCard destekliyorsa)
                      // Ancak _buildDetailCard şu an sadece IconData alıyor. Onu değiştirmemiz lazım veya simgeyi icon parametresine uydurmamız lazım.
                      // Hızlı çözüm: PlatformLogo'yu ikon yerine kullanmak için _buildDetailCard'ı güncellememiz gerek.
                      // Şimdilik burada IconData bekleyen yere dummy bir ikon verip, içeriği değiştirebiliriz ama en temiz yolu _buildDetailCard'ı refactor etmek.
                      Icons.apps,
                      customLeading: PlatformLogo(
                        platformName: subscription.platform!,
                        size: 24,
                      ),
                    ),

                  if (subscription.notes != null &&
                      subscription.notes!.isNotEmpty)
                    _buildDetailCard(
                      context,
                      'Notlar',
                      subscription.notes!,
                      Icons.notes,
                    ),

                  const SizedBox(height: 30),

                  // Action Buttons
                  if (subscription.cancellationUrl != null) ...[
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _launchCancellationUrl(context);
                        },
                        icon: Icon(
                          Icons.cancel_presentation,
                          color: Colors.white,
                        ),
                        label: Text(
                          'İptal Et',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _showDeleteDialog(context);
                      },
                      icon: Icon(Icons.delete, color: Colors.red),
                      label: Text(
                        'Sil',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.red,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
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

  Widget _buildDetailCard(
    BuildContext context,
    String title,
    String value,
    IconData icon, {
    Color? iconColor,
    Widget? customLeading,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          customLeading ??
              Icon(
                icon,
                color:
                    iconColor ??
                    Theme.of(context).iconTheme.color?.withValues(alpha: 0.7),
                size: 24,
              ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getRecurringText(String? type) {
    switch (type) {
      case 'monthly':
        return 'Aylık';
      case 'quarterly':
        return '3 Aylık';
      case 'yearly':
        return 'Yıllık';
      default:
        return 'Belirtilmemiş';
    }
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text(
          'Aboneliği Sil',
          style: GoogleFonts.poppins(
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        content: Text(
          '${subscription.name} aboneliğini silmek istediğinize emin misiniz?',
          style: GoogleFonts.poppins(
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'İptal',
              style: GoogleFonts.poppins(
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              context.read<SubscriptionViewModel>().deleteSubscription(
                subscription.id,
              );
              Navigator.pop(dialogContext);
              Navigator.pop(context);
            },
            child: Text('Sil', style: GoogleFonts.poppins(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _launchCancellationUrl(BuildContext context) async {
    final url = Uri.parse(subscription.cancellationUrl!);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Link açılamadı: $url')));
    }
  }
}
