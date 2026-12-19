import 'package:shared_preferences/shared_preferences.dart';
import 'package:campus_lost/features/profile/domain/settings_repository.dart';

class SharedPreferencesSettingsRepository implements SettingsRepository {
  static const String _themeKey = 'theme_mode';

  @override
  Future<AppThemeMode> loadThemeMode() async {
    final preferences = await SharedPreferences.getInstance();

    final savedMode = preferences.getString(_themeKey);

    return AppThemeMode.values.firstWhere(
      (mode) => mode.name == savedMode,
      orElse: () => AppThemeMode.system,
    );
  }

  @override
  Future<void> saveThemeMode(AppThemeMode mode) async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setString(_themeKey, mode.name);
  }
}
