import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:campus_lost/core/router/app_routes.dart';
import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/claim/presentation/providers/claims_provider.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/core/widgets/empty_view.dart';
import 'package:campus_lost/core/widgets/error_retry_view.dart';
import 'package:campus_lost/core/widgets/loading_view.dart';

class MyActivityScreen extends ConsumerWidget {
  const MyActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final itemsAsync = ref.watch(itemsProvider);
    final claimsAsync = ref.watch(claimsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Activity')),
      body: user == null
          ? const EmptyView(
              message: 'Please sign in to see your activity.',
              icon: Icons.lock_outline,
            )
          : itemsAsync.when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorRetryView(
                message: describeFailure(error),
                onRetry: () {
                  ref.invalidate(itemsProvider);
                  ref.invalidate(claimsProvider);
                },
              ),
              data: (items) => claimsAsync.when(
                loading: () => const LoadingView(),
                error: (error, _) => ErrorRetryView(
                  message: describeFailure(error),
                  onRetry: () => ref.invalidate(claimsProvider),
                ),
                data: (claims) {
                  final myItems = items
                      .where((i) => i.reporterId == user.id)
                      .toList();
                  final myClaims = claims
                      .where((c) => c.claimantId == user.id)
                      .toList();

                  String titleFor(String itemId) {
                    for (final item in items) {
                      if (item.id == itemId) return item.title;
                    }
                    return 'Item $itemId';
                  }

                  final titleStyle = Theme.of(context).textTheme.titleLarge;

                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(itemsProvider);
                      ref.invalidate(claimsProvider);
                      try {
                        await ref.read(itemsProvider.future);
                        await ref.read(claimsProvider.future);
                      } catch (_) {
                        // The screen shows the error with a Retry button.
                      }
                    },
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text('My reports', style: titleStyle),
                        const SizedBox(height: 8),
                        if (myItems.isEmpty)
                          const Text('You have not reported any items yet.'),
                        for (final item in myItems)
                          Builder(
                            builder: (context) {
                              // Found reports by others that link to this item.
                              final matches = items
                                  .where(
                                    (found) =>
                                        item.type == ReportType.lost &&
                                        found.type == ReportType.found &&
                                        found.matchedItemId == item.id &&
                                        found.reporterId != user.id &&
                                        found.status != ItemStatus.returned,
                                  )
                                  .toList();

                              return Card(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ListTile(
                                      title: Text(item.title),
                                      subtitle: Text(
                                        '${item.type == ReportType.lost ? 'Lost' : 'Found'}'
                                        ' · ${item.category.label} · ${item.location}',
                                      ),
                                      trailing: Text(item.status.name),
                                      onTap: () => context.push(
                                        AppRoutes.itemDetails(item.id),
                                      ),
                                    ),
                                    if (matches.isNotEmpty) ...[
                                      const Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        child: Chip(
                                          avatar: Icon(Icons.link),
                                          label: Text('Possible match'),
                                        ),
                                      ),
                                      for (final found in matches)
                                        TextButton.icon(
                                          onPressed: () => context.push(
                                            AppRoutes.itemDetails(found.id),
                                          ),
                                          icon: const Icon(Icons.visibility),
                                          label: Text(
                                            'View found item: ${found.title}',
                                          ),
                                        ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          ),
                        const SizedBox(height: 24),
                        Text('My claims', style: titleStyle),
                        const SizedBox(height: 8),
                        if (myClaims.isEmpty)
                          const Text('You have not claimed any items yet.'),
                        for (final claim in myClaims)
                          Card(
                            child: ListTile(
                              title: Text(titleFor(claim.itemId)),
                              subtitle: Text(claim.message),
                              trailing: Text(claim.status.name),
                              onTap: () => context.push(
                                AppRoutes.itemDetails(claim.itemId),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}
