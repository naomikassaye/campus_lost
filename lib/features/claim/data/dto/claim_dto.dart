import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/core/firebase/firestore_helpers.dart';
import 'package:campus_lost/features/claim/domain/claim_request.dart';
import 'package:campus_lost/features/claim/domain/claim_status.dart';

class ClaimDto {
  const ClaimDto({
    required this.id,
    required this.itemId,
    required this.claimantId,
    required this.claimantName,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String itemId;
  final String claimantId;
  final String claimantName;
  final String message;
  final String status;
  final Timestamp createdAt;

  factory ClaimDto.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) throw ParseException('Claim ${doc.id} has no data.');
    return ClaimDto(
      id: doc.id,
      itemId: readString(data, 'itemId'),
      claimantId: readString(data, 'claimantId'),
      claimantName: readString(data, 'claimantName'),
      message: readString(data, 'message'),
      status: readString(data, 'status'),
      createdAt: readTimestamp(data, 'createdAt'),
    );
  }

  factory ClaimDto.fromDomain(ClaimRequest claim) => ClaimDto(
    id: claim.id,
    itemId: claim.itemId,
    claimantId: claim.claimantId,
    claimantName: claim.claimantName,
    message: claim.message,
    status: claim.status.name,
    createdAt: Timestamp.fromDate(claim.createdAt),
  );

  ClaimRequest toDomain() => ClaimRequest(
    id: id,
    itemId: itemId,
    claimantId: claimantId,
    claimantName: claimantName,
    message: message,
    status: parseEnum(ClaimStatus.values, status, 'status'),
    createdAt: createdAt.toDate(),
  );

  Map<String, dynamic> toMap() => {
    'itemId': itemId,
    'claimantId': claimantId,
    'claimantName': claimantName,
    'message': message,
    'status': status,
    'createdAt': createdAt,
  };
}
