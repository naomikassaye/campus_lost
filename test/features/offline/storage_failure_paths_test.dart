import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:campus_lost/core/widgets/loading_view.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/claim/presentation/claim_form_screen.dart';
import 'package:campus_lost/features/feed/data/in_memory_item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/profile/data/shared_preferences_cache_maintenance.dart';
import 'package:campus_lost/features/profile/data/shared_preferences_settings_repository.dart';
import 'package:campus_lost/features/profile/domain/settings_repository.dart';
import 'package:campus_lost/features/report_item/data/services/report_draft_image_storage.dart';

const _preferences = MethodChannel('plugins.flutter.io/shared_preferences');
const _paths = MethodChannel('plugins.flutter.io/path_provider');

void _mock(
  MethodChannel channel,
  Future<Object?> Function(MethodCall)? handler,
) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, handler);
}

void _failPreferences(String failing) {
  _mock(_preferences, (call) async {
    if (call.method.startsWith(failing)) {
      throw PlatformException(code: 'storage-failed');
    }
    if (call.method.startsWith('getAll')) {
      return <String, Object>{'flutter.campus_cache_items': 'cached'};
    }
    return true;
  });
}

class _BrokenFile implements File {
  @override
  String get path => 'photo.jpg';

  @override
  Future<bool> exists() async => true;

  @override
  Future<File> copy(String newPath) async {
    throw const FileSystemException('copy failed');
  }

  @override
  Future<FileSystemEntity> delete({bool recursive = false}) async {
    throw const FileSystemException('delete failed');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ExistingDirectory implements Directory {
  _ExistingDirectory(this.path);

  @override
  final String path;

  @override
  Future<bool> exists() async => true;

  @override
  bool existsSync() => true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PendingItems extends InMemoryItemRepository {
  final pending = Completer<List<ItemReport>>();

  @override
  Future<List<ItemReport>> getAll() => pending.future;
}

Future<T> _withBrokenFiles<T>(Future<T> Function() action) =>
    IOOverrides.runZoned(
      action,
      createFile: (_) => _BrokenFile(),
      createDirectory: _ExistingDirectory.new,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('preference failures', () {
    setUp(SharedPreferences.resetStatic);
    tearDown(() => _mock(_preferences, null));

    final throwsStorageError = throwsA(isA<PlatformException>());

    test('a failed read reaches the caller', () async {
      _failPreferences('getAll');

      await expectLater(
        SharedPreferencesSettingsRepository().loadThemeMode(),
        throwsStorageError,
      );
      await expectLater(
        SharedPreferencesCacheMaintenance().read('items'),
        throwsStorageError,
      );
    });

    test('a failed write reaches the caller', () async {
      _failPreferences('set');

      await expectLater(
        SharedPreferencesSettingsRepository().saveThemeMode(AppThemeMode.dark),
        throwsStorageError,
      );
      await expectLater(
        SharedPreferencesCacheMaintenance().save('items', 'value'),
        throwsStorageError,
      );
    });

    test('a failed clear reaches the caller', () async {
      _failPreferences('remove');

      await expectLater(
        SharedPreferencesCacheMaintenance().clear(),
        throwsStorageError,
      );
    });
  });

  group('draft image failures', () {
    setUp(() => _mock(_paths, (_) async => 'documents'));
    tearDown(() => _mock(_paths, null));

    final throwsFileError = throwsA(isA<FileSystemException>());

    test('a failed copy reaches the caller', () async {
      await expectLater(
        _withBrokenFiles(
          () => ReportDraftImageStorage().saveImage(XFile('photo.jpg')),
        ),
        throwsFileError,
      );
    });

    test('a failed delete reaches the caller', () async {
      await expectLater(
        _withBrokenFiles(
          () => ReportDraftImageStorage().deleteImage('photo.jpg'),
        ),
        throwsFileError,
      );
    });
  });

  testWidgets('claim form shows loading', (tester) async {
    final items = _PendingItems();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWithValue(null),
          itemRepositoryProvider.overrideWithValue(items),
        ],
        child: const MaterialApp(home: ClaimFormScreen(itemId: 'item-1')),
      ),
    );
    await tester.pump();

    expect(find.byType(LoadingView), findsOneWidget);
  });
}
