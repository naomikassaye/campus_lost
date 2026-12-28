import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:campus_lost/core/router/app_routes.dart';
import 'package:campus_lost/features/feed/domain/item_report.dart';
import 'package:campus_lost/features/feed/domain/item_status.dart';
import 'package:campus_lost/features/feed/presentation/providers/items_provider.dart';
import 'package:campus_lost/features/item_details/domain/place_repository.dart';
import 'package:campus_lost/features/report_item/domain/models/report_item_enums.dart';
import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/core/widgets/empty_view.dart';
import 'package:campus_lost/core/widgets/error_retry_view.dart';
import 'package:campus_lost/core/widgets/loading_view.dart';

import 'package:campus_lost/features/report_item/presentation/widgets/report_photo.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  final _searchController = TextEditingController();

  ReportType? _typeFilter;
  ItemCategory? _categoryFilter;
  ItemStatus? _statusFilter;
  Campus? _campusFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ItemReport> _filterItems(List<ItemReport> items) {
    final query = _searchController.text.trim().toLowerCase();

    return items.where((item) {
      final matchesSearch =
          item.title.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query);

      final matchesType = _typeFilter == null || item.type == _typeFilter;

      final matchesCategory =
          _categoryFilter == null || item.category == _categoryFilter;

      final matchesStatus =
          _statusFilter == null || item.status == _statusFilter;

      final matchesCampus =
          _campusFilter == null ||
          Campus.fromLocation(item.location) == _campusFilter;

      return matchesSearch &&
          matchesType &&
          matchesCategory &&
          matchesStatus &&
          matchesCampus;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(itemsProvider);
    final enlargedText = MediaQuery.textScalerOf(context).scale(16) > 16;

    return Scaffold(
      appBar: AppBar(title: const Text('CampusLost')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search items...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      ),
              ),
            ),
          ),
          _buildFilters(),
          Expanded(
            child: itemsAsync.when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorRetryView(
                message: describeFailure(error),
                onRetry: () => ref.invalidate(itemsProvider),
              ),
              data: (items) {
                final filteredItems = _filterItems(items);
                if (items.isEmpty) {
                  return const EmptyView(
                    message: 'No items have been reported yet.',
                  );
                }
                if (filteredItems.isEmpty) {
                  return const EmptyView(
                    message: 'No items match your search or filters.',
                    icon: Icons.search_off,
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: filteredItems.length,
                  itemBuilder: (context, index) {
                    final item = filteredItems[index];

                    return Card(
                      child: ListTile(
                        leading: item.imageUrl != null
                            ? ReportPhoto(
                                path: item.imageUrl!,
                                width: 48,
                                height: 48,
                              )
                            : CircleAvatar(
                                child: Icon(
                                  item.type == ReportType.lost
                                      ? Icons.search
                                      : Icons.inventory_2_outlined,
                                ),
                              ),
                        title: Text(item.title),
                        subtitle: Text(
                          '${item.type.label.toUpperCase()} • '
                          '${item.category.label} • ${item.location}\n'
                          '${item.description}',
                          maxLines: enlargedText ? null : 3,
                          overflow: enlargedText
                              ? TextOverflow.clip
                              : TextOverflow.ellipsis,
                        ),
                        trailing: Text(item.status.label),
                        isThreeLine: true,
                        onTap: () {
                          context.push(AppRoutes.itemDetails(item.id));
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    final largeText = MediaQuery.textScalerOf(context).scale(16) >= 24;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          DropdownButton<ReportType?>(
            isExpanded: largeText,
            itemHeight: largeText ? null : kMinInteractiveDimension,
            value: _typeFilter,
            hint: const Text('Type'),
            items: [
              const DropdownMenuItem<ReportType?>(
                value: null,
                child: Text('All types'),
              ),
              ...ReportType.values.map(
                (type) => DropdownMenuItem<ReportType?>(
                  value: type,
                  child: Text(type.label.toUpperCase()),
                ),
              ),
            ],
            onChanged: (value) {
              setState(() => _typeFilter = value);
            },
          ),
          DropdownButton<ItemCategory?>(
            isExpanded: largeText,
            itemHeight: largeText ? null : kMinInteractiveDimension,
            value: _categoryFilter,
            hint: const Text('Category'),
            items: [
              const DropdownMenuItem<ItemCategory?>(
                value: null,
                child: Text('All categories'),
              ),
              ...ItemCategory.values.map(
                (category) => DropdownMenuItem<ItemCategory?>(
                  value: category,
                  child: Text(category.label),
                ),
              ),
            ],
            onChanged: (value) {
              setState(() => _categoryFilter = value);
            },
          ),
          DropdownButton<ItemStatus?>(
            isExpanded: largeText,
            itemHeight: largeText ? null : kMinInteractiveDimension,
            value: _statusFilter,
            hint: const Text('Status'),
            items: [
              const DropdownMenuItem<ItemStatus?>(
                value: null,
                child: Text('All statuses'),
              ),
              ...ItemStatus.values.map(
                (status) => DropdownMenuItem<ItemStatus?>(
                  value: status,
                  child: Text(status.label),
                ),
              ),
            ],
            onChanged: (value) {
              setState(() => _statusFilter = value);
            },
          ),
          DropdownButton<Campus?>(
            isExpanded: largeText,
            itemHeight: largeText ? null : kMinInteractiveDimension,
            value: _campusFilter,
            hint: const Text('Campus'),
            items: [
              const DropdownMenuItem<Campus?>(
                value: null,
                child: Text('All campuses'),
              ),
              ...Campus.values.map(
                (campus) => DropdownMenuItem<Campus?>(
                  value: campus,
                  child: Text(campus.label),
                ),
              ),
            ],
            onChanged: (value) {
              setState(() => _campusFilter = value);
            },
          ),
        ],
      ),
    );
  }
}
