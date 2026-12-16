import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/widgets/empty_view.dart';
import 'package:campus_lost/core/widgets/error_retry_view.dart';
import 'package:campus_lost/core/widgets/loading_view.dart';

Widget _wrap(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}

void main() {
  testWidgets('LoadingView shows a progress indicator', (tester) async {
    await tester.pumpWidget(_wrap(const LoadingView()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('ErrorRetryView shows the message and calls onRetry', (
    tester,
  ) async {
    var retries = 0;

    await tester.pumpWidget(
      _wrap(ErrorRetryView(message: 'No connection', onRetry: () => retries++)),
    );

    expect(find.text('No connection'), findsOneWidget);

    await tester.tap(find.text('Retry'));

    expect(retries, 1);
  });

  testWidgets('EmptyView shows the message', (tester) async {
    await tester.pumpWidget(_wrap(const EmptyView(message: 'No items yet')));

    expect(find.text('No items yet'), findsOneWidget);
  });
}
