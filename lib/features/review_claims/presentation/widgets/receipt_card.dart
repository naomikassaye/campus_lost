import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/review_claims/presentation/providers/review_claims_providers.dart';

/// A found item that is waiting to be handed to the custodian.
class ReceiptCard extends ConsumerWidget {
  const ReceiptCard({required this.item, super.key});

  final ItemReport item;

  Future<void> _confirm(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ref
        .read(reviewActionsProvider.notifier)
        .confirmReceipt(item);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Receipt confirmed.' : 'Could not confirm receipt. Try again.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isWorking = ref.watch(reviewActionsProvider);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('Location: ${item.location}'),
            if (item.handoverPoint != null)
              Text('Handover point: ${item.handoverPoint}'),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                key: Key('receipt-${item.id}'),
                onPressed: isWorking ? null : () => _confirm(context, ref),
                icon: const Icon(Icons.inventory_2_outlined),
                label: const Text('Confirm receipt'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
