import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:campus_lost/core/errors/app_exception.dart';
import 'package:campus_lost/features/item_details/presentation/place_lookup_provider.dart';

class PlaceSection extends ConsumerWidget {
  const PlaceSection({required this.location, super.key});

  final String location;

  Future<void> _openMap(
    BuildContext context,
    double latitude,
    double longitude,
  ) async {
    final uri = Uri.parse(
      'https://www.openstreetmap.org/?mlat=$latitude&mlon=$longitude'
      '#map=18/$latitude/$longitude',
    );

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open the map.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placeAsync = ref.watch(placeLookupProvider(location));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Map', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        placeAsync.when(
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
                  ref.invalidate(placeLookupProvider(location));
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
          data: (place) {
            if (place == null) {
              return const Text('No map location found.');
            }

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place.displayName),
                    const SizedBox(height: 8),
                    Text('Coordinates: ${place.latitude}, ${place.longitude}'),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            _openMap(context, place.latitude, place.longitude),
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
      ],
    );
  }
}
