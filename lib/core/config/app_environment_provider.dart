import 'package:campus_lost/core/config/app_environment.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final appEnvironmentProvider = Provider<AppEnvironment>((ref) {
  throw StateError('appEnvironmentProvider must be overridden at startup.');
});
