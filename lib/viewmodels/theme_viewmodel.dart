import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeViewModel extends ChangeNotifier {
  bool _isDarkMode = true;
  SharedPreferences? _prefs;

  bool get isDarkMode => _isDarkMode;

  ThemeViewModel() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    _prefs = await SharedPreferences.getInstance();
    _isDarkMode = _prefs?.getBool('isDarkMode') ?? true;
    notifyListeners();
  }

  Future<void> toggleTheme(bool value) async {
    _isDarkMode = value;
    _prefs?.setBool('isDarkMode', value);
    notifyListeners();
  }

  // Dark Theme - Pitch Black
  ThemeData get darkTheme => ThemeData.dark().copyWith(
    scaffoldBackgroundColor: Colors.black, // Tam siyah
    primaryColor: Color(0xFFE91E63),
    colorScheme: ColorScheme.dark(
      primary: Color(0xFFE91E63),
      secondary: Color(0xFF2196F3),
      surface: Color(0xFF121212),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.black,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    cardColor: Color(0xFF1C1C1E), // Apple style dark gray for cards
    dividerColor: Colors.grey[800],
    textTheme: TextTheme(
      bodyLarge: TextStyle(color: Colors.white),
      bodyMedium: TextStyle(color: Colors.white70),
      titleLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    ),
    iconTheme: IconThemeData(color: Colors.white),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: Color(0xFF1C1C1E)),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.black,
      indicatorColor: Colors.white.withValues(alpha: 0.1),
      iconTheme: WidgetStateProperty.all(IconThemeData(color: Colors.white)),
      labelTextStyle: WidgetStateProperty.all(
        TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
      ),
    ),
  );

  // Light Theme - Clean White
  ThemeData get lightTheme => ThemeData.light().copyWith(
    scaffoldBackgroundColor: Colors.white,
    primaryColor: Color(0xFFE91E63),
    colorScheme: ColorScheme.light(
      primary: Color(0xFFE91E63),
      secondary: Color(0xFF2196F3),
      surface: Colors.white,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.black),
      titleTextStyle: TextStyle(
        color: Colors.black,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    cardColor: Color(0xFFF5F5F7), // Apple style light gray for cards
    dividerColor: Colors.grey[300],
    textTheme: TextTheme(
      bodyLarge: TextStyle(color: Colors.black),
      bodyMedium: TextStyle(color: Colors.black87),
      titleLarge: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
    ),
    iconTheme: IconThemeData(color: Colors.black),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: Colors.white),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: Colors.black.withValues(alpha: 0.1),
      iconTheme: WidgetStateProperty.all(IconThemeData(color: Colors.black)),
      labelTextStyle: WidgetStateProperty.all(
        TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
      ),
    ),
  );
}
