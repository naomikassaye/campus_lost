import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/core/firebase/firestore_helpers.dart';

enum _Color { red, green }

Future<void> _failWith(String code) => guardFirestore<void>(
  () async => throw FirebaseException(plugin: 'cloud_firestore', code: code),
);

void main() {
  group('guardFirestore', () {
    test(
      'permission-denied and unauthenticated become PermissionException',
      () async {
        await expectLater(
          _failWith('permission-denied'),
          throwsA(isA<PermissionException>()),
        );
        await expectLater(
          _failWith('unauthenticated'),
          throwsA(isA<PermissionException>()),
        );
      },
    );

    test('unavailable and deadline-exceeded become NetworkException', () async {
      await expectLater(
        _failWith('unavailable'),
        throwsA(isA<NetworkException>()),
      );
      await expectLater(
        _failWith('deadline-exceeded'),
        throwsA(isA<NetworkException>()),
      );
    });

    test('not-found becomes NotFoundException', () async {
      await expectLater(
        _failWith('not-found'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('any other code becomes ServerException with status 0', () async {
      await expectLater(
        _failWith('aborted'),
        throwsA(
          isA<ServerException>().having((e) => e.statusCode, 'statusCode', 0),
        ),
      );
    });

    test('a success is passed through', () async {
      expect(await guardFirestore(() async => 42), 42);
    });

    test('a ParseException is not changed', () async {
      await expectLater(
        guardFirestore<void>(() async => throw const ParseException('bad')),
        throwsA(isA<ParseException>()),
      );
    });
  });

  group('parseEnum', () {
    test('finds a value by name', () {
      expect(parseEnum(_Color.values, 'green', 'color'), _Color.green);
    });

    test('an unknown name throws ParseException', () {
      expect(
        () => parseEnum(_Color.values, 'blue', 'color'),
        throwsA(isA<ParseException>()),
      );
    });
  });

  group('field readers', () {
    test('readString rejects a wrong type or a missing key', () {
      expect(() => readString({'a': 1}, 'a'), throwsA(isA<ParseException>()));
      expect(() => readString({}, 'a'), throwsA(isA<ParseException>()));
    });

    test(
      'readOptionalString accepts null and missing, rejects a wrong type',
      () {
        expect(readOptionalString({'a': null}, 'a'), isNull);
        expect(readOptionalString({}, 'a'), isNull);
        expect(
          () => readOptionalString({'a': 1}, 'a'),
          throwsA(isA<ParseException>()),
        );
      },
    );

    test('readTimestamp rejects a string', () {
      expect(
        () => readTimestamp({'a': '2026-12-01'}, 'a'),
        throwsA(isA<ParseException>()),
      );
    });
  });
}
