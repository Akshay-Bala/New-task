import 'current_weather.dart';
import 'weather_forecast_day.dart';

class WeatherReport {
  const WeatherReport({
    required this.current,
    required this.forecast,
  });

  final CurrentWeather current;
  final List<WeatherForecastDay> forecast;
}
