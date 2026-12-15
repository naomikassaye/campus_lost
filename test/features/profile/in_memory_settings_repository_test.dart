import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/features/profile/data/in_memory_settings_repository.dart';
import 'package:campus_lost/features/profile/domain/settings_repository.dart';

void main() {
  test('starts with the system theme', () async {
    expect(
      await InMemorySettingsRepository().loadThemeMode(),
      AppThemeMode.system,
    );
  });

  test('loads what was saved', () async {
    final repo = InMemorySettingsRepository();

    await repo.saveThemeMode(AppThemeMode.dark);

    expect(await repo.loadThemeMode(), AppThemeMode.dark);
  });

  test('supports an initial theme preference', () async {
    final repo = InMemorySettingsRepository(AppThemeMode.light);

    expect(await repo.loadThemeMode(), AppThemeMode.light);
  });

  test('supports changing the theme multiple times', () async {
    final repo = InMemorySettingsRepository();

    for (final mode in AppThemeMode.values) {
      await repo.saveThemeMode(mode);
      expect(await repo.loadThemeMode(), mode);
    }
  });
}
