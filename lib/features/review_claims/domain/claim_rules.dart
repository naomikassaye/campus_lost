import 'package:campus_lost/features/claim/domain/claim_request.dart';
import 'package:campus_lost/features/claim/domain/claim_status.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';

/// Business rules for what a custodian may do with a claim.
abstract final class ClaimRules {
  /// A found item that the custodian has not received yet.
  static bool canConfirmReceipt(ItemReport? item) {
    if (item == null) return false;
    return item.type == ReportType.found && item.status == ItemStatus.open;
  }

  /// A claim can be approved only after the custodian has received the item.
  static bool canApprove(ItemReport? item) {
    if (item == null) return false;
    return item.type == ReportType.found && item.status == ItemStatus.held;
  }

  /// An item can be marked returned after its claim was approved.
  static bool canMarkReturned(ClaimRequest claim, ItemReport? item) {
    if (item == null) return false;
    return claim.status == ClaimStatus.approved &&
        item.status == ItemStatus.claimed;
  }
}
