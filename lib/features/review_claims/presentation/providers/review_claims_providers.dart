import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campus_lost/features/claim/domain/claim_request.dart';
import 'package:campus_lost/features/claim/domain/claim_status.dart';
import 'package:campus_lost/features/claim/presentation/providers/claims_provider.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/review_claims/domain/claim_rules.dart';

class ClaimFilterNotifier extends Notifier<ClaimStatus> {
  @override
  ClaimStatus build() => ClaimStatus.pending;

  void select(ClaimStatus status) => state = status;
}

final claimFilterProvider = NotifierProvider<ClaimFilterNotifier, ClaimStatus>(
  ClaimFilterNotifier.new,
);

/// The two lists a custodian works through.
enum ReviewView { claims, receipts }

class ReviewViewNotifier extends Notifier<ReviewView> {
  @override
  ReviewView build() => ReviewView.claims;

  void select(ReviewView view) => state = view;
}

final reviewViewProvider = NotifierProvider<ReviewViewNotifier, ReviewView>(
  ReviewViewNotifier.new,
);

class ReviewActionsNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  Future<bool> approve(ClaimRequest claim) async {
    if (state) return false;
    state = true;
    try {
      await ref.read(claimsProvider.notifier).approve(claim.id);
      ref.invalidate(itemsProvider);
      try {
        await ref.read(itemsProvider.future);
      } catch (_) {}
      state = false;
      return true;
    } catch (_) {
      state = false;
      return false;
    }
  }

  Future<bool> reject(ClaimRequest claim) async {
    if (state) return false;
    state = true;
    try {
      await ref
          .read(claimsProvider.notifier)
          .updateStatus(claim.id, ClaimStatus.rejected);
      state = false;
      return true;
    } catch (_) {
      state = false;
      return false;
    }
  }

  /// Records that the custodian now holds the found item (open to held).
  Future<bool> confirmReceipt(ItemReport item) async {
    if (state || !ClaimRules.canConfirmReceipt(item)) return false;
    state = true;
    try {
      await ref
          .read(itemsProvider.notifier)
          .updateStatus(item.id, ItemStatus.held);
      state = false;
      return true;
    } catch (_) {
      state = false;
      return false;
    }
  }

  Future<bool> markReturned(String itemId) async {
    if (state) return false;
    state = true;
    try {
      await ref
          .read(itemsProvider.notifier)
          .updateStatus(itemId, ItemStatus.returned);
      state = false;
      return true;
    } catch (_) {
      state = false;
      return false;
    }
  }
}

final reviewActionsProvider = NotifierProvider<ReviewActionsNotifier, bool>(
  ReviewActionsNotifier.new,
);
