import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeState {
  final ThemeMode themeMode;
  final Color primaryColor;

  ThemeState({required this.themeMode, required this.primaryColor});
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeState>((ref) {
  throw UnimplementedError();
});

class ThemeNotifier extends StateNotifier<ThemeState> {
  final SharedPreferences _prefs;

  ThemeNotifier(this._prefs) : super(_loadInitialTheme(_prefs));

  static ThemeState _loadInitialTheme(SharedPreferences prefs) {
    final isDark = prefs.getBool('isDark') ?? true;
    final colorValue = prefs.getInt('primaryColor') ?? 0xFFD4AF37;

    return ThemeState(
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      primaryColor: Color(colorValue),
    );
  }

  void setTheme({ThemeMode? themeMode, Color? primaryColor}) {
    final newState = ThemeState(
      themeMode: themeMode ?? state.themeMode,
      primaryColor: primaryColor ?? state.primaryColor,
    );
    state = newState;
    _saveTheme(newState);
  }

  void _saveTheme(ThemeState themeState) {
    _prefs.setBool('isDark', themeState.themeMode == ThemeMode.dark);
    _prefs.setInt('primaryColor', themeState.primaryColor.value);
  }
}