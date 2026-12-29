import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/core/firebase/firestore_helpers.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';

class ItemDto {
  const ItemDto({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.handoverPoint,
    required this.imageUrl,
    required this.reporterId,
    required this.createdAt,
    required this.status,
    this.matchedItemId,
  });

  final String id;
  final String type;
  final String title;
  final String description;
  final String category;
  final String location;
  final String? handoverPoint;
  final String? imageUrl;
  final String reporterId;
  final Timestamp createdAt;
  final String status;
  final String? matchedItemId;

  factory ItemDto.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) throw ParseException('Item ${doc.id} has no data.');
    return ItemDto(
      id: doc.id,
      type: readString(data, 'type'),
      title: readString(data, 'title'),
      description: readString(data, 'description'),
      category: readString(data, 'category'),
      location: readString(data, 'location'),
      handoverPoint: readOptionalString(data, 'handoverPoint'),
      imageUrl: readOptionalString(data, 'imageUrl'),
      reporterId: readString(data, 'reporterId'),
      createdAt: readTimestamp(data, 'createdAt'),
      status: readString(data, 'status'),
      matchedItemId: readOptionalString(data, 'matchedItemId'),
    );
  }

  factory ItemDto.fromDomain(ItemReport item) => ItemDto(
    id: item.id,
    type: item.type.name,
    title: item.title,
    description: item.description,
    category: item.category.name,
    location: item.location,
    handoverPoint: item.handoverPoint,
    imageUrl: item.imageUrl,
    reporterId: item.reporterId,
    createdAt: Timestamp.fromDate(item.createdAt),
    status: item.status.name,
    matchedItemId: item.matchedItemId,
  );

  ItemReport toDomain() => ItemReport(
    id: id,
    type: parseEnum(ReportType.values, type, 'type'),
    title: title,
    description: description,
    category: parseEnum(ItemCategory.values, category, 'category'),
    location: location,
    handoverPoint: handoverPoint,
    imageUrl: imageUrl,
    reporterId: reporterId,
    createdAt: createdAt.toDate(),
    status: parseEnum(ItemStatus.values, status, 'status'),
    matchedItemId: matchedItemId,
  );

  Map<String, dynamic> toMap() => {
    'type': type,
    'title': title,
    'description': description,
    'category': category,
    'location': location,
    'handoverPoint': handoverPoint,
    'imageUrl': imageUrl,
    'reporterId': reporterId,
    'createdAt': createdAt,
    'status': status,
    'matchedItemId': ?matchedItemId,
  };
}
