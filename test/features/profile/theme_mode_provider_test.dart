import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/theme/theme_mode_provider.dart';
import 'package:campus_lost/features/profile/domain/settings_repository.dart';

void main() {
  test('restores the previously saved theme', () async {
    final repository = _FakeSettingsRepository(savedMode: AppThemeMode.dark);

    final container = ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
    );

    container.read(themeModeProvider);

    await Future<void>.delayed(Duration.zero);

    expect(container.read(themeModeProvider), ThemeMode.dark);

    container.dispose();
  });

  test('persists a user theme selection', () async {
    final repository = _FakeSettingsRepository();

    final container = ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
    );

    final notifier = container.read(themeModeProvider.notifier);

    await notifier.setMode(ThemeMode.light);

    expect(container.read(themeModeProvider), ThemeMode.light);
    expect(repository.savedMode, AppThemeMode.light);

    container.dispose();
  });

  test(
    'delayed restoration does not override a newer user selection',
    () async {
      final loading = Completer<AppThemeMode>();

      final repository = _FakeSettingsRepository(loadResult: loading.future);

      final container = ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
      );

      container.read(themeModeProvider);

      final notifier = container.read(themeModeProvider.notifier);

      await notifier.setMode(ThemeMode.dark);

      loading.complete(AppThemeMode.light);

      await Future<void>.delayed(Duration.zero);

      expect(container.read(themeModeProvider), ThemeMode.dark);
      expect(repository.savedMode, AppThemeMode.dark);

      container.dispose();
    },
  );

  test('falls back to system theme when loading fails', () async {
    final repository = _FakeSettingsRepository(
      loadError: Exception('Loading failed'),
    );

    final container = ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
    );

    container.read(themeModeProvider);

    await Future<void>.delayed(Duration.zero);

    expect(container.read(themeModeProvider), ThemeMode.system);

    container.dispose();
  });

  test('keeps selected theme when saving fails', () async {
    final repository = _FakeSettingsRepository(
      saveError: Exception('Saving failed'),
    );

    final container = ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
    );

    final notifier = container.read(themeModeProvider.notifier);

    await expectLater(notifier.setMode(ThemeMode.dark), completes);

    expect(container.read(themeModeProvider), ThemeMode.dark);

    container.dispose();
  });

  test(
    'does not update state after notifier disposal during loading',
    () async {
      final loading = Completer<AppThemeMode>();

      final repository = _FakeSettingsRepository(loadResult: loading.future);

      final container = ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
      );

      container.read(themeModeProvider);

      container.dispose();

      loading.complete(AppThemeMode.dark);

      await Future<void>.delayed(Duration.zero);
    },
  );
}

class _FakeSettingsRepository implements SettingsRepository {
  _FakeSettingsRepository({
    this.savedMode = AppThemeMode.system,
    this.loadResult,
    this.loadError,
    this.saveError,
  });

  AppThemeMode savedMode;
  final Future<AppThemeMode>? loadResult;
  final Object? loadError;
  final Object? saveError;

  @override
  Future<AppThemeMode> loadThemeMode() async {
    if (loadError != null) {
      throw loadError!;
    }

    return await (loadResult ?? Future.value(savedMode));
  }

  @override
  Future<void> saveThemeMode(AppThemeMode mode) async {
    if (saveError != null) {
      throw saveError!;
    }

    savedMode = mode;
  }
}
