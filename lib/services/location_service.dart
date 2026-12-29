import 'dart:math' as math;

import 'package:geolocator/geolocator.dart';

import '../models/prayer_models.dart';

class LocationResult {
  const LocationResult({
    this.location,
    this.errorMessage,
  });

  final CityLocation? location;
  final String? errorMessage;

  bool get isSuccess => location != null;
}

class LocationService {
  static Future<LocationResult> detectCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult(
          errorMessage: 'خدمة الموقع (GPS) غير مفعّلة على الجهاز.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const LocationResult(
            errorMessage: 'تم رفض إذن الوصول للموقع. يمكنك اختيار مدينتك يدوياً.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(
          errorMessage:
              'إذن الموقع مرفوض بشكل دائم. فعّله من إعدادات الآيفون أو اختر المدينة يدوياً.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 12),
        ),
      );

      final nearest = _findNearestCity(position.latitude, position.longitude);
      final isNearKnownCity = nearest.distanceKm <= 80.0;

      return LocationResult(
        location: CityLocation(
          name: isNearKnownCity ? nearest.city.name : 'موقعي الحالي',
          country: isNearKnownCity ? nearest.city.country : 'GPS',
          latitude: position.latitude,
          longitude: position.longitude,
          isGps: true,
        ),
      );
    } catch (_) {
      return const LocationResult(
        errorMessage: 'تعذر تحديد الموقع حالياً. تأكد من تفعيل GPS أو اختر مدينتك يدوياً.',
      );
    }
  }

  static ({CityLocation city, double distanceKm}) _findNearestCity(
    double lat,
    double lng,
  ) {
    var bestCity = PresetCities.defaultCity;
    var bestDist = double.infinity;

    for (final city in PresetCities.all) {
      final d = _haversineKm(lat, lng, city.latitude, city.longitude);
      if (d < bestDist) {
        bestDist = d;
        bestCity = city;
      }
    }

    return (city: bestCity, distanceKm: bestDist);
  }

  static double _haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const r = 6371.0;
    final dLat = (lat2 - lat1) * math.pi / 180.0;
    final dLon = (lon2 - lon1) * math.pi / 180.0;
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180.0) *
            math.cos(lat2 * math.pi / 180.0) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }
}
