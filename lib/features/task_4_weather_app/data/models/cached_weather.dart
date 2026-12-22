import 'current_weather.dart';
import 'weather_forecast_day.dart';
import 'weather_report.dart';

class CachedWeather {
  const CachedWeather({
    required this.report,
    required this.locationName,
    required this.lastUpdated,
  });

  final WeatherReport report;
  final String locationName;
  final DateTime lastUpdated;

  Map<String, Object> toJson() {
    return {
      'locationName': locationName,
      'current': {
        'temperatureCelsius': report.current.temperatureCelsius,
        'weatherCode': report.current.weatherCode,
        'isDay': report.current.isDay,
      },
      'forecast': report.forecast
          .map(
            (day) => {
              'date': day.date.toIso8601String(),
              'temperatureMaxCelsius': day.temperatureMaxCelsius,
              'temperatureMinCelsius': day.temperatureMinCelsius,
              'weatherCode': day.weatherCode,
            },
          )
          .toList(),
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory CachedWeather.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    final forecast = json['forecast'];
    final lastUpdated = json['lastUpdated'];
    final locationName = json['locationName'];
    if (lastUpdated is! String ||
        (locationName != null && locationName is! String)) {
      throw const FormatException('Cached weather data is invalid.');
    }

    if (current is Map<String, dynamic> && forecast is List<dynamic>) {
      return CachedWeather(
        report: _readReport(current, forecast),
        locationName: locationName as String? ?? 'Current location',
        lastUpdated: DateTime.parse(lastUpdated),
      );
    }

    return _readLegacyCache(json, lastUpdated, locationName);
  }

  static WeatherReport _readReport(
    Map<String, dynamic> current,
    List<dynamic> forecastJson,
  ) {
    final temperature = current['temperatureCelsius'];
    final weatherCode = current['weatherCode'];
    final isDay = current['isDay'];
    if (temperature is! num || weatherCode is! int || isDay is! bool) {
      throw const FormatException('Cached current weather is invalid.');
    }

    final forecast = forecastJson.map((dayJson) {
      if (dayJson is! Map<String, dynamic>) {
        throw const FormatException('Cached forecast data is invalid.');
      }

      final date = dayJson['date'];
      final maximum = dayJson['temperatureMaxCelsius'];
      final minimum = dayJson['temperatureMinCelsius'];
      final code = dayJson['weatherCode'];
      if (date is! String ||
          maximum is! num ||
          minimum is! num ||
          code is! int) {
        throw const FormatException('Cached forecast data is invalid.');
      }

      return WeatherForecastDay(
        date: DateTime.parse(date),
        temperatureMaxCelsius: maximum.toDouble(),
        temperatureMinCelsius: minimum.toDouble(),
        weatherCode: code,
      );
    }).toList();

    return WeatherReport(
      current: CurrentWeather(
        temperatureCelsius: temperature.toDouble(),
        weatherCode: weatherCode,
        isDay: isDay,
      ),
      forecast: forecast,
    );
  }

  static CachedWeather _readLegacyCache(
    Map<String, dynamic> json,
    String lastUpdated,
    Object? locationName,
  ) {
    final temperature = json['temperatureCelsius'];
    final weatherCode = json['weatherCode'];
    final isDay = json['isDay'];
    if (temperature is! num || weatherCode is! int || isDay is! bool) {
      throw const FormatException('Cached weather data is invalid.');
    }

    return CachedWeather(
      report: WeatherReport(
        current: CurrentWeather(
          temperatureCelsius: temperature.toDouble(),
          weatherCode: weatherCode,
          isDay: isDay,
        ),
        forecast: const [],
      ),
      locationName: locationName as String? ?? 'Current location',
      lastUpdated: DateTime.parse(lastUpdated),
    );
  }
}
