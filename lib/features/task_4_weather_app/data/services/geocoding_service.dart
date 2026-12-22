import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:productcart/core/config/api.dart';

import '../models/weather_location.dart';

class GeocodingService {
  Future<List<WeatherLocation>> searchCities(String query) async {
    final uri = ApiEndpoints.geocodingSearchUri(query: query);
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
