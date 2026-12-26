import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/config/app_environment.dart';
import 'package:campus_lost/core/config/app_environment_provider.dart';

void main() {
  group('AppEnvironment', () {
    test('development flavor selects development environment', () {
      expect(
        AppEnvironment.fromFlavor('development'),
        AppEnvironment.development,
      );
    });

    test('production flavor selects production environment', () {
      expect(
        AppEnvironment.fromFlavor('production'),
        AppEnvironment.production,
      );
    });

    test('missing flavor is rejected', () {
      expect(() => AppEnvironment.fromFlavor(null), throwsStateError);
    });

    test('unknown flavor is rejected', () {
      expect(() => AppEnvironment.fromFlavor('unknown'), throwsStateError);
    });

    test('only development uses Firebase emulators', () {
      expect(AppEnvironment.development.usesEmulators, isTrue);
      expect(AppEnvironment.production.usesEmulators, isFalse);
    });

    test('development uses the isolated Firebase project', () {
      expect(AppEnvironment.developmentProjectId, 'demo-campuslost');
    });

    test('development uses the local REST server', () {
      final uri = Uri.parse(AppEnvironment.development.placeServiceBaseUrl);

      expect(uri.scheme, 'http');
      expect(uri.host, AppEnvironment.emulatorHost);
      expect(uri.port, 8787);
    });

    test('production uses the public Nominatim endpoint', () {
      expect(
        AppEnvironment.production.placeServiceBaseUrl,
        'https://nominatim.openstreetmap.org',
      );
    });
    test('environment provider supports production override', () {
      final container = ProviderContainer.test(
        overrides: [
          appEnvironmentProvider.overrideWithValue(AppEnvironment.production),
        ],
      );

      expect(container.read(appEnvironmentProvider), AppEnvironment.production);
    });
    test('development accepts configuration without overrides', () {
      expect(
        () => AppEnvironment.development.validateConfiguration(
          hasLegacyEmulatorFlag: false,
          hasEmulatorHostOverride: false,
        ),
        returnsNormally,
      );
    });

    test('production accepts configuration without overrides', () {
      expect(
        () => AppEnvironment.production.validateConfiguration(
          hasLegacyEmulatorFlag: false,
          hasEmulatorHostOverride: false,
        ),
        returnsNormally,
      );
    });

    test('development accepts a custom emulator host', () {
      expect(
        () => AppEnvironment.development.validateConfiguration(
          hasLegacyEmulatorFlag: false,
          hasEmulatorHostOverride: true,
        ),
        returnsNormally,
      );
    });

    test('production rejects a custom emulator host', () {
      expect(
        () => AppEnvironment.production.validateConfiguration(
          hasLegacyEmulatorFlag: false,
          hasEmulatorHostOverride: true,
        ),
        throwsStateError,
      );
    });

    test('development rejects the legacy emulator flag', () {
      expect(
        () => AppEnvironment.development.validateConfiguration(
          hasLegacyEmulatorFlag: true,
          hasEmulatorHostOverride: false,
        ),
        throwsStateError,
      );
    });

    test('production rejects the legacy emulator flag', () {
      expect(
        () => AppEnvironment.production.validateConfiguration(
          hasLegacyEmulatorFlag: true,
          hasEmulatorHostOverride: false,
        ),
        throwsStateError,
      );
    });

    test('environment provider requires an explicit override', () {
      final container = ProviderContainer.test();

      expect(
        () => container.read(appEnvironmentProvider),
        throwsA(
          predicate<Object>(
            (error) => error.toString().contains(
              'appEnvironmentProvider must be overridden at startup.',
            ),
          ),
        ),
      );
    });
    test('resolve selects development and accepts a host override', () {
      expect(
        AppEnvironment.resolve(
          isAndroid: true,
          flavor: 'development',
          hasLegacyEmulatorFlag: false,
          hasEmulatorHostOverride: true,
        ),
        AppEnvironment.development,
      );
    });

    test('resolve selects production with valid configuration', () {
      expect(
        AppEnvironment.resolve(
          isAndroid: true,
          flavor: 'production',
          hasLegacyEmulatorFlag: false,
          hasEmulatorHostOverride: false,
        ),
        AppEnvironment.production,
      );
    });

    test('resolve rejects missing and unknown Android flavors', () {
      for (final flavor in [null, 'unknown']) {
        expect(
          () => AppEnvironment.resolve(
            isAndroid: true,
            flavor: flavor,
            hasLegacyEmulatorFlag: false,
            hasEmulatorHostOverride: false,
          ),
          throwsStateError,
        );
      }
    });

    test('resolve rejects the legacy flag in development', () {
      expect(
        () => AppEnvironment.resolve(
          isAndroid: true,
          flavor: 'development',
          hasLegacyEmulatorFlag: true,
          hasEmulatorHostOverride: false,
        ),
        throwsStateError,
      );
    });

    test('resolve rejects the legacy flag in production', () {
      expect(
        () => AppEnvironment.resolve(
          isAndroid: true,
          flavor: 'production',
          hasLegacyEmulatorFlag: true,
          hasEmulatorHostOverride: false,
        ),
        throwsStateError,
      );
    });

    test('resolve rejects emulator host overrides in production', () {
      expect(
        () => AppEnvironment.resolve(
          isAndroid: true,
          flavor: 'production',
          hasLegacyEmulatorFlag: false,
          hasEmulatorHostOverride: true,
        ),
        throwsStateError,
      );
    });

    test('resolve preserves the non-Android environment selection', () {
      expect(
        AppEnvironment.resolve(
          isAndroid: false,
          flavor: null,
          hasLegacyEmulatorFlag: false,
          hasEmulatorHostOverride: false,
        ),
        AppEnvironment.production,
      );
    });

    test('resolve rejects emulator settings on non-Android platforms', () {
      expect(
        () => AppEnvironment.resolve(
          isAndroid: false,
          flavor: null,
          hasLegacyEmulatorFlag: true,
          hasEmulatorHostOverride: false,
        ),
        throwsStateError,
      );

      expect(
        () => AppEnvironment.resolve(
          isAndroid: false,
          flavor: null,
          hasLegacyEmulatorFlag: false,
          hasEmulatorHostOverride: true,
        ),
        throwsStateError,
      );
    });
  });
}
