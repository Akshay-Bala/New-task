import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/current_weather.dart';
import '../models/weather_forecast_day.dart';
import '../models/weather_report.dart';

class OpenMeteoWeatherService {
  Future<WeatherReport> fetchWeather({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'current': 'temperature_2m,weather_code,is_day',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
      'forecast_days': '5',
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
    final daily = responseJson['daily'] as Map<String, dynamic>;
    final dates = daily['time'] as List<dynamic>;
    final weatherCodes = daily['weather_code'] as List<dynamic>;
    final temperaturesMax = daily['temperature_2m_max'] as List<dynamic>;
    final temperaturesMin = daily['temperature_2m_min'] as List<dynamic>;

    return WeatherReport(
      current: CurrentWeather(
        temperatureCelsius: (current['temperature_2m'] as num).toDouble(),
        weatherCode: current['weather_code'] as int,
        isDay: current['is_day'] == 1,
      ),
      forecast: List<WeatherForecastDay>.generate(
        dates.length,
        (index) => WeatherForecastDay(
          date: DateTime.parse(dates[index] as String),
          temperatureMaxCelsius: (temperaturesMax[index] as num).toDouble(),
          temperatureMinCelsius: (temperaturesMin[index] as num).toDouble(),
          weatherCode: weatherCodes[index] as int,
        ),
      ),
    );
  }
}
