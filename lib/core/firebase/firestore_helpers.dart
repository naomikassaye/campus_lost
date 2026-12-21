import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/core/errors/app_exception.dart';

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

AppException appExceptionFromFirebase(FirebaseException e) => switch (e.code) {
  'permission-denied' || 'unauthenticated' => const PermissionException(
    'You are not allowed to do this.',
  ),
  'unavailable' || 'deadline-exceeded' => const NetworkException(
    'No connection. Check your internet and try again.',
  ),
  'not-found' => const NotFoundException(
    'We could not find what you asked for.',
  ),
  _ => ServerException(e.message ?? 'Something went wrong.', 0),
};

Future<T> guardFirestore<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on FirebaseException catch (e) {
    throw appExceptionFromFirebase(e);
  }
}

T parseEnum<T extends Enum>(List<T> values, String name, String field) {
  final value = values.asNameMap()[name];
  if (value == null) throw ParseException('Unknown $field "$name".');
  return value;
}

String readString(Map<String, dynamic> data, String key) {
  final value = data[key];
  if (value is String) return value;
  throw ParseException('Missing or invalid "$key".');
}

String? readOptionalString(Map<String, dynamic> data, String key) {
  final value = data[key];
  if (value == null) return null;
  if (value is String) return value;
  throw ParseException('Invalid "$key".');
}

Timestamp readTimestamp(Map<String, dynamic> data, String key) {
  final value = data[key];
  if (value is Timestamp) return value;
  throw ParseException('Missing or invalid "$key".');
}
