import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:param_cepte/viewmodels/theme_viewmodel.dart';
import 'package:param_cepte/viewmodels/subscription_viewmodel.dart';
import 'package:param_cepte/services/notification_service.dart';
import 'package:param_cepte/services/auth_service.dart';
import 'package:param_cepte/services/permission_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/budget_settings_dialog.dart';
import 'privacy_policy_screen.dart';
import 'package:param_cepte/l10n/app_localizations.dart';
import 'package:new_version_plus/new_version_plus.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _appLockEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final lockEnabled = await AuthService.isAppLockEnabled();
    if (mounted) {
      setState(() {
        _appLockEnabled = lockEnabled;
      });
    }
  }

  void _toggleAppLock(bool value) async {
    final success = await AuthService.toggleAppLock(value);
    if (success && mounted) {
      setState(() {
        _appLockEnabled = value;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value ? 'Uygulama kilidi açıldı' : 'Uygulama kilidi kapatıldı',
          ),
          backgroundColor: value ? Colors.green : Colors.orange,
        ),
      );
    } else {
      // Başarısız ise (iptal edildi veya hata), switch eski haline dönsün
      if (mounted) {
        setState(() {
          // Force rebuild to reset switch visually if needed, though state wasn't changed yet technically.
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeViewModel = Provider.of<ThemeViewModel>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          AppLocalizations.of(context)!.settings,
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color:
                Theme.of(context).textTheme.titleLarge?.color ?? Colors.white,
          ),
        ),
        iconTheme: IconThemeData(
          color: Theme.of(context).iconTheme.color ?? Colors.white,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSectionTitle(AppLocalizations.of(context)!.appearance),
          _buildSwitchTile(
            title: AppLocalizations.of(context)!.darkMode,
            subtitle: AppLocalizations.of(context)!.themeDesc,
            icon: Icons.dark_mode,
            value: themeViewModel.isDarkMode,
            onChanged: (val) {
              themeViewModel.toggleTheme(val);
            },
          ),
          const SizedBox(height: 25),

          _buildSectionTitle(AppLocalizations.of(context)!.security),
          _buildSwitchTile(
            title: AppLocalizations.of(context)!.appLock,
            subtitle: AppLocalizations.of(context)!.securityDesc,
            icon: Icons.security,
            value: _appLockEnabled,
            onChanged: _toggleAppLock,
          ),
          const SizedBox(height: 25),

          _buildSectionTitle(AppLocalizations.of(context)!.financial),
          _buildActionTile(
            title: AppLocalizations.of(context)!.budgetSettings,
            subtitle: AppLocalizations.of(context)!.budgetDesc,
            icon: Icons.savings,
            color: Colors.green,
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => const BudgetSettingsDialog(),
              );
            },
          ),
          const SizedBox(height: 25),

          _buildSectionTitle(AppLocalizations.of(context)!.notifications),
          _buildSwitchTile(
            title: AppLocalizations.of(context)!.notificationsEnable,
            subtitle: AppLocalizations.of(context)!.notificationsDesc,
            icon: Icons.notifications_active,
            value: _notificationsEnabled,
            onChanged: (val) async {
              if (val) {
                final status = await Permission.notification.status;
                if (status.isPermanentlyDenied) {
                  await openAppSettings();
                } else {
                  if (context.mounted) {
                    await PermissionService.requestInitialPermissions(context);
                    final newStatus = await Permission.notification.status;
                    if (newStatus.isGranted && context.mounted) {
                      setState(() => _notificationsEnabled = true);
                    }
                  }
                }
              } else {
                setState(() => _notificationsEnabled = false);
                await NotificationService.cancelAllNotifications();
              }
            },
          ),
          _buildActionTile(
            title: AppLocalizations.of(context)!.testNotification,
            subtitle: AppLocalizations.of(context)!.testNotificationDesc,
            icon: Icons.notification_important,
            color: Colors.orange,
            onTap: () async {
              await NotificationService.showInstantNotification(
                title: '🔔 Test Bildirimi',
                body: 'Bildirimler sorunsuz çalışıyor! 🚀',
              );
              if (!mounted) return;
              ScaffoldMessenger.of(this.context).showSnackBar(
                SnackBar(
                  content: Text('Test bildirimi gönderildi'),
                  backgroundColor: Colors.green,
                ),
              );
            },
          ),
          const SizedBox(height: 25),

          _buildSectionTitle(AppLocalizations.of(context)!.dataManagement),
          _buildActionTile(
            title: AppLocalizations.of(context)!.backupData,
            subtitle: AppLocalizations.of(context)!.backupDesc,
            icon: Icons.upload_file,
            color: Colors.blue,
            onTap: () =>
                context.read<SubscriptionViewModel>().createBackup(context),
          ),
          _buildActionTile(
            title: AppLocalizations.of(context)!.restoreData,
            subtitle: AppLocalizations.of(context)!.restoreDesc,
            icon: Icons.download_for_offline,
            color: Colors.green,
            onTap: () =>
                context.read<SubscriptionViewModel>().restoreBackup(context),
          ),
          _buildActionTile(
            title: AppLocalizations.of(context)!.deleteAllData,
            subtitle: AppLocalizations.of(context)!.deleteAllDesc,
            icon: Icons.delete_forever,
            color: Colors.red,
            onTap: () => _showDeleteAllDialog(context),
          ),
          const SizedBox(height: 25),

          _buildSectionTitle(AppLocalizations.of(context)!.application),
          _buildActionTile(
            title: AppLocalizations.of(context)!.rateUs,
            subtitle: AppLocalizations.of(context)!.rateUsDesc,
            icon: Icons.star_rate,
            color: Colors.amber,
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: Theme.of(context).cardColor,
                  title: Text(
                    'Teşekkürler! 🌟',
                    style: GoogleFonts.poppins(
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                  ),
                  content: Text(
                    'Desteğiniz bizim için çok önemli. Play Store\'da bizi değerlendirirseniz çok seviniriz!',
                    style: GoogleFonts.poppins(
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(
                        'Kapat',
                        style: GoogleFonts.poppins(color: Colors.grey),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _handleRateUs();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                      ),
                      child: Text(
                        'Puan Ver',
                        style: GoogleFonts.poppins(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          _buildActionTile(
            title: AppLocalizations.of(context)!.privacyPolicy,
            subtitle: AppLocalizations.of(context)!.privacyDesc,
            icon: Icons.privacy_tip,
            color: Colors.purple,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PrivacyPolicyScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 25),

          _buildSectionTitle(AppLocalizations.of(context)!.about),
          _buildActionTile(
            title: AppLocalizations.of(context)!.otherApps,
            subtitle: AppLocalizations.of(context)!.otherAppsDesc,
            icon: Icons.apps,
            color: Color(0xFF2196F3),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Market sayfasına yönlendiriliyor...')),
              );
            },
          ),
          const SizedBox(height: 15),
          const SizedBox(height: 15),
          _buildInfoTile(
            title: AppLocalizations.of(context)!.version,
            subtitle: '1.0.0',
            icon: Icons.info_outline,
            onTap: () {
              // Version Check Easter Egg
              _handleVersionTap();
            },
          ),
          _buildInfoTile(
            title: AppLocalizations.of(context)!.developer,
            subtitle: 'Main Vortex Software',
            icon: Icons.code,
            onTap: () {
              // Instagram Easter Egg
              _handleDeveloperTap();
            },
          ),
          const SizedBox(height: 50),
          Center(
            child: Text(
              'Şükrü Baş',
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: Theme.of(
                  context,
                ).disabledColor.withValues(alpha: 0.05), // Extremely subtle
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15, left: 5),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        title: Text(
          title,
          style: GoogleFonts.poppins(
            color: Theme.of(context).textTheme.bodyLarge?.color,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.poppins(
            color: Theme.of(
              context,
            ).textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
            fontSize: 12,
          ),
        ),
        secondary: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
            ),
          ),
          child: Icon(
            icon,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        activeThumbColor: Colors.white,
        activeTrackColor: Colors.black,
        inactiveThumbColor: Colors.grey,
        inactiveTrackColor: Colors.grey.withValues(alpha: 0.3),
      ),
    );
  }

  Widget _buildActionTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    // Override color with monochrome if needed, or keep semantic color but styled elegantly
    final displayColor =
        Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: ListTile(
        onTap: onTap,
        title: Text(
          title,
          style: GoogleFonts.poppins(
            color: displayColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.poppins(
            color: Theme.of(
              context,
            ).textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
            fontSize: 12,
          ),
        ),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
            ),
          ),
          child: Icon(icon, color: displayColor),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: Theme.of(context).iconTheme.color?.withValues(alpha: 0.3),
        ),
      ),
    );
  }

  Widget _buildInfoTile({
    required String title,
    required String subtitle,
    required IconData icon,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
          ),
        ),
        child: ListTile(
          title: Text(
            title,
            style: GoogleFonts.poppins(
              color: Theme.of(context).textTheme.bodyLarge?.color,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: GoogleFonts.poppins(
              color: Theme.of(
                context,
              ).textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
              fontSize: 12,
            ),
          ),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
              ),
            ),
            child: Icon(
              icon,
              color: Theme.of(
                context,
              ).textTheme.bodyLarge?.color?.withValues(alpha: 0.7),
            ),
          ),
        ),
      ),
    );
  }

  int _devTapCount = 0;
  int _versionTapCount = 0;
  DateTime? _lastDevTap;
  DateTime? _lastVersionTap;

  void _handleDeveloperTap() async {
    final now = DateTime.now();
    if (_lastDevTap == null ||
        now.difference(_lastDevTap!) > const Duration(seconds: 1)) {
      _devTapCount = 0;
    }
    _lastDevTap = now;
    _devTapCount++;

    if (_devTapCount == 3) {
      _devTapCount = 0;
      const url = 'https://www.instagram.com/mhmmdd_00/'; // User's Instagram
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Instagram sayfası açılamadı.')));
      }
    }
  }

  void _handleRateUs() async {
    const packageName = 'com.paramcepte.app';
    final url = Uri.parse("market://details?id=$packageName");
    final webUrl = Uri.parse(
      "https://play.google.com/store/apps/details?id=$packageName",
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(webUrl)) {
      await launchUrl(webUrl, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Market sayfası açılamadı.')));
    }
  }

  void _handleVersionTap() async {
    final now = DateTime.now();
    if (_lastVersionTap == null ||
        now.difference(_lastVersionTap!) > const Duration(seconds: 1)) {
      _versionTapCount = 0;
    }
    _lastVersionTap = now;
    _versionTapCount++;

    if (_versionTapCount == 3) {
      _versionTapCount = 0;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sürüm kontrol ediliyor...'),
          backgroundColor: Colors.black87,
          duration: Duration(seconds: 1),
        ),
      );

      try {
        final newVersion = NewVersionPlus(androidId: 'com.paramcepte.app');

        final status = await newVersion.getVersionStatus();

        if (!mounted) return;

        if (status == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Sürüm bilgisi alınamadı (Market kaydı yok mu?)'),
              backgroundColor: Colors.orange,
            ),
          );
          return;
        }

        if (status.canUpdate) {
          _showUpdateDialog(status);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Uygulamanız güncel! (${status.localVersion})'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showUpdateDialog(VersionStatus status) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text(
          'Güncelleme Mevcut! 🚀',
          style: GoogleFonts.poppins(
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        content: Text(
          'Yeni sürüm: ${status.storeVersion}\nSizin sürümünüz: ${status.localVersion}\n\nDaha iyi bir deneyim için güncellemenizi tavsiye ederiz.',
          style: GoogleFonts.poppins(
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Sonra',
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              status.appStoreLink.isNotEmpty
                  ? launchUrl(
                      Uri.parse(status.appStoreLink),
                      mode: LaunchMode.externalApplication,
                    )
                  : null;
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
            ),
            child: Text(
              'Güncelle',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteAllDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text(
          AppLocalizations.of(context)!.deleteAllConfirmTitle,
          style: GoogleFonts.poppins(
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        content: Text(
          AppLocalizations.of(context)!.deleteAllConfirmMessage,
          style: GoogleFonts.poppins(
            color: Theme.of(
              context,
            ).textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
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
                ).textTheme.bodyMedium?.color?.withValues(alpha: 0.5),
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              context.read<SubscriptionViewModel>().deleteAllData();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Tüm veriler başarıyla silindi.'),
                  backgroundColor: Colors.black87,
                ),
              );
            },
            child: Text(
              AppLocalizations.of(context)!.confirmDelete,
              style: GoogleFonts.poppins(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
