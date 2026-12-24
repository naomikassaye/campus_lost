import 'package:flutter/material.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:image_picker/image_picker.dart';

void main() => runApp(const MaterialApp(home: _Probe()));

class _Probe extends StatefulWidget {
  const _Probe();

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  final _labeler = ImageLabeler(
    options: ImageLabelerOptions(confidenceThreshold: 0.1),
  );
  String _output = 'Pick a photo.';

  Future<void> _run(ImageSource source) async {
    try {
      final photo = await ImagePicker().pickImage(source: source);
      if (photo == null) return;

      final watch = Stopwatch()..start();
      final labels = await _labeler.processImage(
        InputImage.fromFilePath(photo.path),
      );
      final lines = [
        '${watch.elapsedMilliseconds} ms',
        for (final label in labels)
          '${label.label}  ${label.confidence.toStringAsFixed(2)}',
      ];
      debugPrint(lines.join('\n'));
      if (mounted) setState(() => _output = lines.join('\n'));
    } catch (error) {
      if (mounted) setState(() => _output = 'Failed: $error');
    }
  }

  @override
  void dispose() {
    _labeler.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ML Kit probe')),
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