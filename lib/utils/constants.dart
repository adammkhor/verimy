// lib/utils/constants.dart
import 'package:latlong2/latlong.dart';

class AppConstants {
  // TODO: Replace with your actual campus coordinates.
  // The list should form a closed polygon (first and last points are the same).
  static const List<LatLng> campusBounds = [
    LatLng(28.5493420, 77.2737230),
    LatLng(28.5489230, 77.2743720),
    LatLng(28.5481450, 77.2745490),
    LatLng(28.5474340, 77.2742750),
    LatLng(28.5473060, 77.2741250),
    LatLng(28.5432210, 77.2725530),
    LatLng(28.5440410, 77.2697480),
    LatLng(28.5451250, 77.2700050),
    LatLng(28.5450450, 77.2725050),
    LatLng(28.5466140, 77.2728320),
    LatLng(28.5461050, 77.2697050),
    LatLng(28.5468820, 77.2689910),
    LatLng(28.5493420, 77.2737230),
  ];

  // TODO: Replace with a long, random, and secret string for password security.
  static const String salt = 'adammkhorsAppisthebest';
}
