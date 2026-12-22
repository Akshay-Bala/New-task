import 'current_weather.dart';

class CachedWeather {
  const CachedWeather({
    required this.weather,
    required this.lastUpdated,
  });

  final CurrentWeather weather;
  final DateTime lastUpdated;

  Map<String, Object> toJson() {
    return {
      'temperatureCelsius': weather.temperatureCelsius,
      'weatherCode': weather.weatherCode,
      'isDay': weather.isDay,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory CachedWeather.fromJson(Map<String, dynamic> json) {
    final temperature = json['temperatureCelsius'];
    final weatherCode = json['weatherCode'];
    final isDay = json['isDay'];
    final lastUpdated = json['lastUpdated'];

    if (temperature is! num ||
        weatherCode is! int ||
        isDay is! bool ||
        lastUpdated is! String) {
      throw const FormatException('Cached weather data is invalid.');
    }

    return CachedWeather(
      weather: CurrentWeather(
        temperatureCelsius: temperature.toDouble(),
        weatherCode: weatherCode,
        isDay: isDay,
      ),
      lastUpdated: DateTime.parse(lastUpdated),
    );
  }
}
