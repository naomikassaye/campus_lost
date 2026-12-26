enum AppEnvironment {
  development,
  production;

  bool get usesEmulators => this == AppEnvironment.development;

  static const developmentProjectId = 'demo-campuslost';

  static const emulatorHost = String.fromEnvironment(
    'FIREBASE_EMULATOR_HOST',
    defaultValue: '10.0.2.2',
  );

  static const authEmulatorPort = 9099;
  static const firestoreEmulatorPort = 8081;
  static const storageEmulatorPort = 9199;
  static const restTestServerPort = 8787;

  static const productionPlaceServiceBaseUrl =
      'https://nominatim.openstreetmap.org';

  String get placeServiceBaseUrl => switch (this) {
    AppEnvironment.development => Uri(
      scheme: 'http',
      host: emulatorHost,
      port: restTestServerPort,
    ).toString(),
    AppEnvironment.production => productionPlaceServiceBaseUrl,
  };

  void validateConfiguration({
    required bool hasLegacyEmulatorFlag,
    required bool hasEmulatorHostOverride,
  }) {
    if (hasLegacyEmulatorFlag) {
      throw StateError(
        'USE_FIREBASE_EMULATOR is no longer supported. '
        'Select the development or production flavor instead.',
      );
    }

    if (!usesEmulators && hasEmulatorHostOverride) {
      throw StateError(
        'FIREBASE_EMULATOR_HOST is only supported in the development flavor.',
      );
    }
  }

  static AppEnvironment resolve({
    required bool isAndroid,
    required String? flavor,
    required bool hasLegacyEmulatorFlag,
    required bool hasEmulatorHostOverride,
  }) {
    final environment = isAndroid
        ? fromFlavor(flavor)
        : AppEnvironment.production;

    environment.validateConfiguration(
      hasLegacyEmulatorFlag: hasLegacyEmulatorFlag,
      hasEmulatorHostOverride: hasEmulatorHostOverride,
    );

    return environment;
  }

  static AppEnvironment fromFlavor(String? flavor) {
    return switch (flavor) {
      'development' => AppEnvironment.development,
      'production' => AppEnvironment.production,
      _ => throw StateError(
        'An explicit development or production flavor is required.',
      ),
    };
  }
}
