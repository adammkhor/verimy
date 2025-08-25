// lib/services/location_service.dart
import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/constants.dart'; // Import your constants

class LocationService {
  final SupabaseClient _supabase;
  StreamSubscription<Position>? _locationSubscription;
  bool _isSharing = false;

  LocationService(this._supabase);

  Future<void> startRealtimeSharing(String groupId) async {
    if (_isSharing) return;

    // 1. Check if location services are enabled on the device
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception(
          'Location services are disabled. Please enable them in your settings.');
    }

    // 2. Request location permission and define 'status' only once
    final status = await Permission.location.request();
    if (!status.isGranted) {
      throw Exception('Location permission was denied.');
    }

    _isSharing = true;
    _locationSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 10, // Update every 10 meters
      ),
    ).listen((position) async {
      await _updateLocation(position, groupId);
    });
  }

  Future<void> stopRealtimeSharing() async {
    await _locationSubscription?.cancel();
    _locationSubscription = null;
    _isSharing = false;
  }

  Future<void> _updateLocation(Position position, String groupId) async {
    // Check if the user is inside the geofence before sending to Supabase.
    if (_isPointInPolygon(LatLng(position.latitude, position.longitude),
        AppConstants.campusBounds)) {
      final userId = _supabase.auth.currentUser!.id;
      // Use 'upsert' to either create a new record or update an existing one
      await _supabase.from('location_updates').upsert({
        'user_id': userId,
        'group_id': groupId,
        'latitude': position.latitude,
        'longitude': position.longitude,
        'accuracy': position.accuracy,
        'is_inside_geofence': true,
        'timestamp': DateTime.now().toIso8601String(),
      },
          onConflict:
              'user_id, group_id'); // Specify columns to check for conflict
    } else {
      // If user is outside, remove their location from the backend.
      final userId = _supabase.auth.currentUser!.id;
      await _supabase
          .from('location_updates')
          .delete()
          .match({'user_id': userId, 'group_id': groupId});
    }
  }

  // Implementation of the Ray-Casting algorithm to check if a point is in a polygon.
  bool _isPointInPolygon(LatLng point, List<LatLng> polygon) {
    int intersectCount = 0;
    for (int j = 0; j < polygon.length - 1; j++) {
      if (_rayCastIntersect(point, polygon[j], polygon[j + 1])) {
        intersectCount++;
      }
    }
    return (intersectCount % 2) == 1; // odd = inside, even = outside
  }

  bool _rayCastIntersect(LatLng point, LatLng vertA, LatLng vertB) {
    double aY = vertA.latitude;
    double bY = vertB.latitude;
    double aX = vertA.longitude;
    double bX = vertB.longitude;
    double pY = point.latitude;
    double pX = point.longitude;

    if ((aY > pY && bY > pY) || (aY < pY && bY < pY) || (aX < pX && bX < pX)) {
      return false;
    }

    double m = (aY - bY) / (aX - bX);
    double bee = (-aX) * m + aY;
    double x = (pY - bee) / m;

    return x > pX;
  }
}
