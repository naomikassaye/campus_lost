// Manual device check of the real item model.
// Run: flutter run -t tool/mlkit_probe.dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:campus_lost/features/image_labelling/data/ml_kit_image_labelling_service.dart';
import 'package:campus_lost/features/image_labelling/domain/category_suggestion.dart';

void main() => runApp(const MaterialApp(home: _Probe()));

class _Probe extends StatefulWidget {
  const _Probe();

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  final _service = MlKitImageLabellingService();
  String _output = 'Pick a photo.';

  Future<void> _run(ImageSource source) async {
    try {
      final photo = await ImagePicker().pickImage(source: source);
      if (photo == null) return;

      final watch = Stopwatch()..start();
      final labels = await _service.labelImage(photo.path);
      final suggestion = suggestCategory(labels);
      final text = [
        '${watch.elapsedMilliseconds} ms',
        'Suggestion: ${suggestion?.category.label ?? 'none'}',
        ...labels.map((label) => '$label'),
      ].join('\n');
      debugPrint(text);
      if (mounted) setState(() => _output = text);
    } catch (error) {
      if (mounted) setState(() => _output = 'Failed: $error');
    }
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Item model probe')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton(
            onPressed: () => _run(ImageSource.camera),
            child: const Text('Camera'),
          ),
          FilledButton(
            onPressed: () => _run(ImageSource.gallery),
            child: const Text('Gallery'),
          ),
          const SizedBox(height: 16),
          SelectableText(_output),
        ],
      ),
    );
  }
}
