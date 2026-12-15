/// Supported application theme preferences.
///
/// Persist the enum name rather than its index.
enum AppThemeMode { system, light, dark }

/// Contract for storing application settings.
abstract interface class SettingsRepository {
  /// Returns [AppThemeMode.system] on the first launch or when
  /// the stored name is unknown.
  Future<AppThemeMode> loadThemeMode();

  /// Saves the selected application theme.
  Future<void> saveThemeMode(AppThemeMode mode);
}
