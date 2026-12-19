import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/features/profile/data/shared_preferences_settings_repository.dart';
import 'package:campus_lost/features/profile/domain/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SharedPreferencesSettingsRepository(),
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  bool _userChangedMode = false;

  @override
  ThemeMode build() {
    _loadSavedMode();
    return ThemeMode.system;
  }

  Future<void> _loadSavedMode() async {
    final savedMode = await ref
        .read(settingsRepositoryProvider)
        .loadThemeMode();

    if (!_userChangedMode) {
      state = _toFlutterThemeMode(savedMode);
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    _userChangedMode = true;
    state = mode;

    await ref
        .read(settingsRepositoryProvider)
        .saveThemeMode(_toAppThemeMode(mode));
  }

  ThemeMode _toFlutterThemeMode(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.system:
        return ThemeMode.system;
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
    }
  }

  AppThemeMode _toAppThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return AppThemeMode.system;
      case ThemeMode.light:
        return AppThemeMode.light;
      case ThemeMode.dark:
        return AppThemeMode.dark;
    }
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
