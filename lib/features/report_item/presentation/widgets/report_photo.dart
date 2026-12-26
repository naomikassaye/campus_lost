import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/features/report_item/presentation/providers/report_photo_provider.dart';

class ReportPhoto extends ConsumerWidget {
  const ReportPhoto({
    required this.path,
    required this.width,
    required this.height,
    super.key,
  });

  final String path;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = ref.watch(reportPhotoBytesProvider(path));
    Widget unavailable() => IconButton(
      tooltip: 'Photo unavailable. Retry.',
      onPressed: () => ref.invalidate(reportPhotoBytesProvider(path)),
      icon: const Icon(Icons.broken_image_outlined),
    );

    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: photo.when(
          skipLoadingOnReload: false,
          skipLoadingOnRefresh: false,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(child: unavailable()),
          data: (bytes) => Image.memory(
            bytes,
            fit: BoxFit.cover,
            semanticLabel: 'Reported item photo',
            errorBuilder: (_, _, _) => Center(child: unavailable()),
          ),
        ),
      ),
    );
  }
}
