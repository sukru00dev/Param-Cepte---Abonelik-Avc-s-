import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/subscription_model.dart';
import 'viewmodels/subscription_viewmodel.dart';
import 'viewmodels/theme_viewmodel.dart';
import 'services/database_service.dart';
import 'services/notification_service.dart';
import 'screens/splash_screen.dart';
import 'screens/search_screen.dart';
import 'screens/history_screen.dart';
import 'screens/statistics_screen.dart';
import 'package:param_cepte/l10n/app_localizations.dart';
import 'screens/settings_screen.dart';
import 'navigator_key.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(SubscriptionModelAdapter());

  try {
    await DatabaseService.init();
  } catch (e) {
    debugPrint('Database init error: $e');
  }

  // Initialize Notifications
  try {
    await NotificationService.init();
  } catch (e) {
    debugPrint('Notification init error: $e');
  }
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SubscriptionViewModel()),
        ChangeNotifierProvider(create: (_) => ThemeViewModel()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeViewModel>(
      builder: (context, themeViewModel, child) {
        return MaterialApp(
          navigatorKey: navigatorKey,
          title: 'Param Cepte',
          debugShowCheckedModeBanner: false,
          theme: themeViewModel.lightTheme,
          darkTheme: themeViewModel.darkTheme,
          themeMode: themeViewModel.isDarkMode
              ? ThemeMode.dark
              : ThemeMode.light,
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SplashScreen(),
          routes: {
            '/search': (context) => const SearchScreen(),
            '/history': (context) => const HistoryScreen(),
            '/statistics': (context) => const StatisticsScreen(),
            '/settings': (context) => const SettingsScreen(),
          },
        );
      },
    );
  }
}
