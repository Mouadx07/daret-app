import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final ThemeMode themeMode;
  const AppSettings({this.themeMode = ThemeMode.system});
}

/// Préférences locales (mode du thème : Système / Clair / Sombre), persistées.
class SettingsController extends StateNotifier<AppSettings> {
  static const _themeKey = 'theme_mode';

  SettingsController() : super(const AppSettings()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_themeKey);
      final mode = ThemeMode.values.where((m) => m.name == saved).firstOrNull;
      if (mode != null && mounted) state = AppSettings(themeMode: mode);
    } catch (_) {
      // Préférences indisponibles : on garde le mode système.
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = AppSettings(themeMode: mode);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, mode.name);
    } catch (_) {
      // Échec d'écriture : le choix reste valable pour la session.
    }
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsController, AppSettings>((ref) => SettingsController());
