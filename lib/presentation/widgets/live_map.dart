// lib/presentation/widgets/live_map.dart

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../providers/location_provider.dart';

class LiveMap extends ConsumerWidget {
  // Pass the active group ID to the map
  final String activeGroupId;
  const LiveMap({required this.activeGroupId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the stream provider; this widget will rebuild when new data arrives
    final locationUpdates = ref.watch(locationUpdatesProvider(activeGroupId));

    return FlutterMap(
      options: const MapOptions(
        initialCenter: LatLng(28.6139, 77.2090), // Example: New Delhi
        initialZoom: 14.0,
      ),
      children: [
        // The map background tiles
        TileLayer(
          urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
          subdomains: const ['a', 'b', 'c'],
        ),
        // The layer that displays user markers
        locationUpdates.when(
          data: (updates) {
            // Create a marker for each location update
            final markers = updates.map((update) {
              return Marker(
                width: 80.0,
                height: 80.0,
                point: LatLng(update.latitude, update.longitude),
                child: const Icon(
                  Icons.person_pin_circle,
                  color: Colors.blue,
                  size: 40.0,
                ),
              );
            }).toList();
            return MarkerLayer(markers: markers);
          },
          // Show a loading indicator or an error message
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error: $err')),
        ),
      ],
    );
  }
}
