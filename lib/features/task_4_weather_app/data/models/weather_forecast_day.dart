import 'current_weather.dart';

class WeatherForecastDay {
  const WeatherForecastDay({
    required this.date,
    required this.temperatureMaxCelsius,
    required this.temperatureMinCelsius,
    required this.weatherCode,
  });

  final DateTime date;
  final double temperatureMaxCelsius;
  final double temperatureMinCelsius;
  final int weatherCode;

  String get condition => weatherConditionForCode(weatherCode);
}
