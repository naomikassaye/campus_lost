import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/core/firebase/firestore_helpers.dart';
import 'package:campus_lost/features/feed/data/dto/item_dto.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_repository.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';

class FirestoreItemRepository implements ItemRepository {
  FirestoreItemRepository(this._firestore);

  final FirebaseFirestore _firestore;
  static const _serverOnly = GetOptions(source: Source.server);

  CollectionReference<Map<String, dynamic>> get _items =>
      _firestore.collection('items');

  @override
  Future<List<ItemReport>> getAll() => guardFirestore(() async {
    final snapshot = await _items
        .orderBy('createdAt', descending: true)
        .get(_serverOnly);
    return [for (final doc in snapshot.docs) ItemDto.fromDoc(doc).toDomain()];
  });

  @override
  Future<ItemReport?> getById(String id) => guardFirestore(() async {
    final doc = await _items.doc(id).get();
    if (!doc.exists) return null;
    return ItemDto.fromDoc(doc).toDomain();
  });

  @override
  Future<ItemReport> add(ItemReport item) => guardFirestore(() async {
    // Explicit submission IDs make retrying the same report idempotent.
    if (item.id.startsWith('report-')) {
      final ref = _items.doc(item.id);
      return _firestore.runTransaction((transaction) async {
        final existing = await transaction.get(ref);
        if (existing.exists) {
          final saved = ItemDto.fromDoc(existing).toDomain();
          if (saved.copyWith(status: item.status) != item) {
            throw const ValidationException(
              'This report ID is already in use.',
            );
          }
          return saved;
        }
        transaction.set(ref, ItemDto.fromDomain(item).toMap());
        return item;
      });
    }
    final ref = await _items.add(ItemDto.fromDomain(item).toMap());
    return item.copyWith(id: ref.id);
  });

  @override
  Future<ItemReport> updateStatus(String id, ItemStatus status) =>
      guardFirestore(() async {
        final ref = _items.doc(id);
        final doc = await ref.get(_serverOnly);
        if (!doc.exists) throw NotFoundException('Item $id was not found.');
        final current = ItemDto.fromDoc(doc).toDomain();

        await ref.update({'status': status.name});
        return current.copyWith(status: status);
      });
}
