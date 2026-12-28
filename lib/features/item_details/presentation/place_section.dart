import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/item_details/domain/place_repository.dart';
import 'package:campus_lost/features/item_details/presentation/place_lookup_provider.dart';

typedef MapUrlLauncher = Future<bool> Function(Uri uri, LaunchMode mode);

class PlaceSection extends ConsumerStatefulWidget {
  const PlaceSection({required this.location, this.launcher, super.key});

  /// Matched locally against known campus names.
  final String location;

  /// Optional launcher override for testing.
  final MapUrlLauncher? launcher;

  @override
  ConsumerState<PlaceSection> createState() => _PlaceSectionState();
}

class _PlaceSectionState extends ConsumerState<PlaceSection> {
  bool _lookupRequested = false;

  @override
  void didUpdateWidget(covariant PlaceSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.location != oldWidget.location) {
      _lookupRequested = false;
    }
  }

  Future<void> _openMap(double latitude, double longitude) async {
    final uri = Uri.parse(
      'https://www.openstreetmap.org/?mlat=$latitude&mlon=$longitude'
      '#map=18/$latitude/$longitude',
    );

    try {
      final launched =
          await (widget.launcher?.call(uri, LaunchMode.externalApplication) ??
              launchUrl(uri, mode: LaunchMode.externalApplication));

      if (!launched && mounted) {
        _showLaunchError();
      }
    } catch (_) {
      if (mounted) {
        _showLaunchError();
      }
    }
  }

  void _showLaunchError() {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Could not open the map.')));
  }

  @override
  Widget build(BuildContext context) {
    final campus = Campus.fromLocation(widget.location);
    if (campus == null) {
      return const Text('Campus map unavailable for this location.');
    }

    final lookup = placeLookupProvider(campus);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Campus map', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Text('${campus.label} · Approximate campus location'),
        const SizedBox(height: 12),
        if (!_lookupRequested)
          OutlinedButton.icon(
            onPressed: () {
              setState(() {
                _lookupRequested = true;
              });
            },
            icon: const Icon(Icons.search),
            label: const Text('Find campus on map'),
          )
        else
          ref
              .watch(lookup)
              .when(
                skipLoadingOnRefresh: false,
                loading: () => Semantics(
                  label: 'Loading map location',
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                ),
                error: (error, stackTrace) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(describeFailure(error)),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () {
                        ref.invalidate(lookup);
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
                data: (place) {
                  if (place == null) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('No map location found.'),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () => ref.invalidate(lookup),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    );
                  }

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(place.displayName),
                          const SizedBox(height: 8),
                          Text(
                            'Coordinates: ${place.latitude}, ${place.longitude}',
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  _openMap(place.latitude, place.longitude),
                              icon: const Icon(Icons.map_outlined),
                              label: const Text('OpenStreetMap'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
        const SizedBox(height: 8),
        const Text(
          '© OpenStreetMap contributors',
          style: TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}
