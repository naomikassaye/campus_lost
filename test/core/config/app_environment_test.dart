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

    test('environment provider supports overrides', () {
      final container = ProviderContainer.test(
        overrides: [
          appEnvironmentProvider.overrideWithValue(AppEnvironment.development),
        ],
      );

      expect(
        container.read(appEnvironmentProvider),
        AppEnvironment.development,
      );
    });
  });
}
