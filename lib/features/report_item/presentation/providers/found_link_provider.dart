import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/features/auth/presentation/providers/auth_providers.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';

/// The lost item the finder chose, waiting for the Report screen to use it.
class FoundLinkRequest extends Notifier<ItemReport?> {
  @override
  ItemReport? build() {
    // Forget the request when the signed-in account changes.
    ref.watch(currentUserProvider.select((user) => user?.id));
    return null;
  }

  void set(ItemReport? item) => state = item;
}

final foundLinkRequestProvider =
    NotifierProvider<FoundLinkRequest, ItemReport?>(FoundLinkRequest.new);
