import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppSettings {
  final ThemeMode themeMode;
  final Locale locale;
  const AppSettings({this.themeMode = ThemeMode.light, this.locale = const Locale('fr')});

  bool get isDark => themeMode == ThemeMode.dark;
  bool get isArabic => locale.languageCode == 'ar';
}

class SettingsController extends StateNotifier<AppSettings> {
  SettingsController() : super(const AppSettings());

  void toggleDark(bool dark) {
    state = AppSettings(
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      locale: state.locale,
    );
  }

  void setLocale(String code) {
    state = AppSettings(
      themeMode: state.themeMode,
      locale: Locale(code),
    );
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsController, AppSettings>((ref) => SettingsController());
