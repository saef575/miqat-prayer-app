import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/cities_data.dart';
import '../models/prayer_models.dart';

/// Searches any city, town, or village worldwide via Open-Meteo Geocoding API
/// (free, no API key required, supports Arabic & English queries).
class CitySearchService {
  static Future<List<CityLocation>> searchOnline(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return const [];

    try {
      final uri = Uri.https(
        'geocoding-api.open-meteo.com',
        '/v1/search',
        {
          'name': trimmed,
          'count': '12',
          'language': 'ar',
          'format': 'json',
        },
      );

      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 6));

      if (response.statusCode != 200) return const [];

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return const [];
      final results = decoded['results'];
      if (results is! List) return const [];

      final cities = <CityLocation>[];
      for (final item in results) {
        if (item is! Map<String, dynamic>) continue;
        final name = (item['name'] as String?)?.trim();
        final lat = (item['latitude'] as num?)?.toDouble();
        final lng = (item['longitude'] as num?)?.toDouble();
        if (name == null || name.isEmpty || lat == null || lng == null) {
          continue;
        }
        final admin1 = (item['admin1'] as String?)?.trim();
        final country = (item['country'] as String?)?.trim() ?? '';
        final subtitle = (admin1 != null &&
                admin1.isNotEmpty &&
                admin1 != name)
            ? '$admin1، $country'
            : country;

        cities.add(
          CityLocation(
            name: name,
            country: subtitle,
            region: CityRegion.world,
            latitude: lat,
            longitude: lng,
          ),
        );
      }
      return cities;
    } catch (_) {
      return const [];
    }
  }
}
