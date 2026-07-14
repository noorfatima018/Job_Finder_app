import 'package:flutter/material.dart';

// Global singleton to hold theme state.
// In a larger app, you'd inject this via Provider or Riverpod.
class ThemeNotifier extends ValueNotifier<ThemeMode> {
  static final ThemeNotifier _instance = ThemeNotifier._internal();

  factory ThemeNotifier() => _instance;

  ThemeNotifier._internal() : super(ThemeMode.light);

  void toggleTheme(bool isDark) {
    value = isDark ? ThemeMode.dark : ThemeMode.light;
  }
}

// Global instance for easy access.
final themeNotifier = ThemeNotifier();
