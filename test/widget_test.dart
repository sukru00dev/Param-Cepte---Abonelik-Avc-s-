import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:param_cepte/main.dart';
import 'package:param_cepte/models/subscription_model.dart';
import 'package:param_cepte/viewmodels/subscription_viewmodel.dart';
import 'package:param_cepte/viewmodels/theme_viewmodel.dart';

void main() {
  setUpAll(() async {
    // Mock Path Provider and Hive
    final tempDir = Directory.systemTemp.createTempSync();
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(SubscriptionModelAdapter());
    }
    await Hive.openBox<SubscriptionModel>('subscriptions');

    // Mock Shared Preferences
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Param Cepte app smoke test', (WidgetTester tester) async {
    // Mock Database Init (since we already opened box)
    // DatabaseService.init() calls initFlutter which we don't want.
    // We already did manual init.

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SubscriptionViewModel()),
          ChangeNotifierProvider(create: (_) => ThemeViewModel()),
        ],
        child: const MyApp(),
      ),
    );

    await tester.pump(const Duration(seconds: 3));

    expect(find.text('Param Cepte'), findsOneWidget);
  });
}
