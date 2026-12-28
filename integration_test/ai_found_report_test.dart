// Story 2, AI part: consent, real on-device model, manual category, upload.
// The picker is faked. Camera capture needs its own device evidence.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:integration_test/integration_test.dart';

import 'package:campus_lost/core/router/app_routes.dart';
import 'package:campus_lost/features/report_item/data/services/image_picker_service.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';

import 'support/harness.dart';

class _Picker implements ImagePickerService {
  _Picker(this.path);

  final String path;

  @override
  Future<XFile?> pickImage(ReportImageSource source) async => XFile(path);
}

Future<String> _syntheticPhoto() async {
  final recorder = ui.PictureRecorder();
  Canvas(
    recorder,
  ).drawRect(const Rect.fromLTWH(0, 0, 224, 224), Paint()..color = Colors.grey);
  final image = await recorder.endRecording().toImage(224, 224);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File('${Directory.systemTemp.path}/synthetic.png');
  await file.writeAsBytes(data!.buffer.asUint8List());
  return file.path;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('story 2: AI consent, then a manual category', (tester) async {
    await startHarness();
    await createUser('finder@aau.edu.et', 'Finder');
    await pumpApp(
      tester,
      overrides: [
        imagePickerServiceProvider.overrideWithValue(
          _Picker(await _syntheticPhoto()),
        ),
      ],
    );
    await signInThroughUi(tester, 'finder@aau.edu.et');
    await waitFor(tester, find.text('No items have been reported yet.'));
    await goTo(tester, AppRoutes.report);
    await tapOn(tester, find.text('Found Item'));

    Finder field(String label) => find.widgetWithText(TextFormField, label);
    await typeInto(tester, field('Item Name'), 'Found thing');
    await typeInto(tester, field('Description'), 'Synthetic test photo item.');
    await typeInto(tester, field('Location'), '6 Kilo');
    await typeInto(tester, field('Handover Point'), 'Guard desk');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(milliseconds: 300));

    await tapOn(tester, find.text('Add image'));
    await tapOn(tester, find.text('Choose from gallery'));
    await tapOn(tester, find.text('Suggest category'));
    await waitFor(tester, find.text('Turn off AI'));
    final end = DateTime.now().add(const Duration(seconds: 20));
    while (find.text('Cancel').evaluate().isNotEmpty &&
        DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(containerOf(tester).read(reportItemProvider).category, isNull);

    await tapOn(tester, find.byType(DropdownButtonFormField<ItemCategory>));
    await tapOn(tester, find.text('Keys').last);
    await tapOn(tester, find.text('Submit Report'));
    await waitFor(
      tester,
      find.text('Your item report has been submitted successfully.'),
    );

    final saved = await FirebaseFirestore.instance
        .collection('items')
        .get(const GetOptions(source: Source.server));
    expect(saved.docs.single.data()['imageUrl'], startsWith('item-photos/'));
  });
}
