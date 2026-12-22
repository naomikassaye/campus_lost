import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firebaseEnabledProvider = Provider<bool>(
  (ref) => Firebase.apps.isNotEmpty,
);
