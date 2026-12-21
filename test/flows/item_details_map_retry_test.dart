import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/item_details/domain/place_location.dart';
import 'package:campus_lost/features/item_details/domain/place_repository.dart';
import 'package:campus_lost/features/item_details/presentation/item_details_screen.dart';
import 'package:campus_lost/features/item_details/presentation/place_lookup_provider.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';

class _RetryPlaces implements PlaceRepository {
  final requests = <Campus>[];

  @override
  Future<PlaceLocation?> findPlace(Campus campus) async {
    requests.add(campus);
    if (requests.length == 1) {
      throw const NetworkException('Campus lookup failed.');
    }
    return const PlaceLocation(
      latitude: 9.0464,
      longitude: 38.75865,
      displayName: 'Faculty of Social Science',
    );
  }
}

void main() {
  testWidgets('open a found item and retry its campus map after an error', (
    tester,
  ) async {
    final items = InMemoryItemRepository();
    final item = await items.add(
      ItemReport(
        id: 'pending',
        title: 'Blue key ring',
        type: ReportType.found,
        description: 'Two silver keys',
        category: ItemCategory.keys,
        location: '6 Kilo',
        handoverPoint: 'Guard desk',
        reporterId: 'finder',
        createdAt: DateTime(2026, 12, 20),
      ),
    );
    final places = _RetryPlaces();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          itemRepositoryProvider.overrideWithValue(items),
          currentUserProvider.overrideWithValue(null),
          placeRepositoryProvider.overrideWithValue(places),
        ],
        child: MaterialApp(home: ItemDetailsScreen(itemId: item.id)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(item.title), findsOneWidget);
    expect(places.requests, isEmpty);

    final lookup = find.text('Find campus on map');
    await tester.ensureVisible(lookup);
    await tester.tap(lookup);
    await tester.pumpAndSettle();
    expect(find.text('Campus lookup failed.'), findsOneWidget);
    expect(places.requests, [Campus.main]);

    final retry = find.text('Retry');
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(places.requests, [Campus.main, Campus.main]);
    expect(find.text('Faculty of Social Science'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });
}
