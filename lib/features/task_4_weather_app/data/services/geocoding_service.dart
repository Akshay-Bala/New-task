import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather_location.dart';

class GeocodingService {
  Future<List<WeatherLocation>> searchCities(String query) async {
    final uri = Uri.https(
      'geocoding-api.open-meteo.com',
      '/v1/search',
      {
        'name': query,
        'count': '5',
        'language': 'en',
        'format': 'json',
      },
    );
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        'Could not search cities (HTTP ${response.statusCode}).',
      );
    }

    final responseJson = jsonDecode(response.body) as Map<String, dynamic>;
    final results = responseJson['results'] as List<dynamic>? ?? [];

    return results
        .map(
          (result) => WeatherLocation.fromJson(
            result as Map<String, dynamic>,
          ),
        )
        .toList();
  }
}
