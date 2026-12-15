import 'package:campus_lost/features/profile/domain/settings_repository.dart';

/// An in-memory settings repository for tests.
class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository([this._mode = AppThemeMode.system]);

  AppThemeMode _mode;

  @override
  Future<AppThemeMode> loadThemeMode() async => _mode;

  @override
  Future<void> saveThemeMode(AppThemeMode mode) async {
    _mode = mode;
  }
}
