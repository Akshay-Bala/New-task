class CurrentWeather {
  const CurrentWeather({
    required this.temperatureCelsius,
    required this.weatherCode,
    required this.isDay,
  });

  final double temperatureCelsius;
  final int weatherCode;
  final bool isDay;

  String get condition => weatherConditionForCode(weatherCode);
}

String weatherConditionForCode(int weatherCode) => switch (weatherCode) {
    0 => 'Clear sky',
    1 => 'Mainly clear',
    2 => 'Partly cloudy',
    3 => 'Overcast',
    45 || 48 => 'Fog',
    51 || 53 || 55 => 'Drizzle',
    56 || 57 => 'Freezing drizzle',
    61 || 63 || 65 => 'Rain',
    66 || 67 => 'Freezing rain',
    71 || 73 || 75 => 'Snowfall',
    77 => 'Snow grains',
    80 || 81 || 82 => 'Rain showers',
    85 || 86 => 'Snow showers',
    95 => 'Thunderstorm',
    96 || 99 => 'Thunderstorm with hail',
    _ => 'Conditions unavailable',
  };
