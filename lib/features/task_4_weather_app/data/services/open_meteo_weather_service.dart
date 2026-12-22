import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/current_weather.dart';

class OpenMeteoWeatherService {
  Future<CurrentWeather> fetchCurrentWeather({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'current': 'temperature_2m,weather_code,is_day',
      'temperature_unit': 'celsius',
      'timezone': 'auto',
    });
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        'Could not load weather (HTTP ${response.statusCode}).',
      );
    }

    final responseJson = jsonDecode(response.body) as Map<String, dynamic>;
    final current = responseJson['current'] as Map<String, dynamic>;

    return CurrentWeather(
      temperatureCelsius: (current['temperature_2m'] as num).toDouble(),
      weatherCode: current['weather_code'] as int,
      isDay: current['is_day'] == 1,
    );
  }
}
