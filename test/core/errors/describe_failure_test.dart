import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/errors/app_exception.dart';

void main() {
  group('describeFailure', () {
    test('uses the message of an AppException', () {
      expect(
        describeFailure(const PermissionException('Only custodians')),
        'Only custodians',
      );
    });

    test('gives a default for each case when the message is empty', () {
      final errors = <AppException>[
        const NetworkException(''),
        const ServerException('', 500),
        const NotFoundException(' '),
        const ValidationException(''),
        const ParseException(''),
        const PermissionException(''),
      ];

      for (final error in errors) {
        expect(describeFailure(error).trim(), isNotEmpty, reason: '$error');
      }
    });

    test('hides the details of an unknown error', () {
      final text = describeFailure(StateError('secret internal detail'));

      expect(text, isNot(contains('secret')));
      expect(text, isNotEmpty);
    });

    test('ServerException keeps its status code', () {
      expect(const ServerException('Service unavailable', 503).statusCode, 503);
    });
  });
}
