import 'package:flutter/material.dart';
import 'package:param_cepte/l10n/app_localizations.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'main_screen.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';

import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _controller.forward();

    // 3 saniye sonra yönlendir
    Timer(const Duration(seconds: 3), () async {
      final prefs = await SharedPreferences.getInstance();
      final seenOnboarding = prefs.getBool('onboarding_seen') ?? false;

      // App Lock Kontrolü
      final isLockEnabled = await AuthService.isAppLockEnabled();
      bool authenticated = true;

      if (isLockEnabled) {
        authenticated = await AuthService.authenticate();
      }

      if (authenticated && mounted) {
        // İzinleri kontrol et ve iste
        if (mounted) {
          await NotificationService.requestPermissions();
        }

        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => seenOnboarding
                  ? const MainScreen()
                  : const OnboardingScreen(),
            ),
          );
        }
      } else if (mounted && isLockEnabled && !authenticated) {
        // Doğrulama başarısız ise kullanıcıya tekrar deneme şansı ver
        _showAuthRetryDialog();
      }
    });
  }

  void _showAuthRetryDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.authRequired),
        content: Text(AppLocalizations.of(context)!.authDescription),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final auth = await AuthService.authenticate();
              if (!mounted) return;

              if (auth) {
                final prefs = await SharedPreferences.getInstance();
                final seenOnboarding =
                    prefs.getBool('onboarding_seen') ?? false;

                if (!mounted) return;

                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => seenOnboarding
                        ? const MainScreen()
                        : const OnboardingScreen(),
                  ),
                );
              } else {
                _showAuthRetryDialog();
              }
            },
            child: Text(AppLocalizations.of(context)!.retry),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Pitch Black
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Modern Wallet Icon
                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 80,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 40),
                // App Name
                Text(
                  'Param Cepte',
                  style: GoogleFonts.poppins(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 10),
                // Tagline
                Text(
                  AppLocalizations.of(context)!.tagline,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.white54,
                    letterSpacing: 3,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                const SizedBox(height: 60),
                // Loading Indicator
                SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
