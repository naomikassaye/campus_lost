import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/features/report_item/presentation/providers/report_item_provider.dart';

class DraftActions extends ConsumerWidget {
  const DraftActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSubmitting = ref.watch(
      reportItemProvider.select((state) => state.isSubmitting),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (ref.watch(draftSaveFailedProvider))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Auto-save failed. Tap Save Draft to try again.',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        OutlinedButton.icon(
          icon: const Icon(Icons.save_outlined),
          label: const Text('Save Draft'),
          onPressed: isSubmitting
              ? null
              : () async {
                  final saved = await ref
                      .read(reportItemProvider.notifier)
                      .saveDraftNow();

                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        saved
                            ? 'Draft saved successfully.'
                            : 'Unable to save draft. Please try again.',
                      ),
                    ),
                  );
                },
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          icon: const Icon(Icons.delete_outline),
          label: const Text('Discard Draft'),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: isSubmitting
              ? null
              : () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Discard Draft?'),
                      content: const Text(
                        'This will permanently delete your saved draft '
                        'and its stored photo. This action cannot be undone.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(dialogContext).pop(false);
                          },
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () {
                            Navigator.of(dialogContext).pop(true);
                          },
                          child: const Text('Discard'),
                        ),
                      ],
                    ),
                  );

                  if (confirmed != true || !context.mounted) return;

                  final discarded = await ref
                      .read(reportItemProvider.notifier)
                      .discardDraft();

                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        discarded
                            ? 'Draft discarded.'
                            : 'Unable to discard draft. Please try again.',
                      ),
                    ),
                  );
                },
        ),
      ],
    );
  }
}
