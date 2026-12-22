import 'package:flutter/foundation.dart';

import '../../data/models/cached_weather.dart';
import '../../data/models/current_weather.dart';
import '../../data/services/location_service.dart';
import '../../data/services/open_meteo_weather_service.dart';
import '../../data/services/weather_cache_service.dart';

class WeatherProvider extends ChangeNotifier {
  WeatherProvider(
    this._locationService,
    this._weatherService,
    this._cacheService,
  );

  final LocationService _locationService;
  final OpenMeteoWeatherService _weatherService;
  final WeatherCacheService _cacheService;

  CurrentWeather? weather;
  DateTime? lastUpdated;
  LocationFailure? locationFailure;
  String? errorMessage;
  String? cacheWarning;
  bool isLoading = false;
  bool isShowingCachedWeather = false;

  Future<void> loadWeather() async {
    if (isLoading) return;

    isLoading = true;
    locationFailure = null;
    errorMessage = null;
    cacheWarning = null;
    isShowingCachedWeather = weather != null;
    notifyListeners();

    if (weather == null) {
      try {
        final cachedWeather = await _cacheService.read();
        if (cachedWeather != null) {
          weather = cachedWeather.weather;
          lastUpdated = cachedWeather.lastUpdated;
          isShowingCachedWeather = true;
          notifyListeners();
        }
      } on Exception catch (error) {
        cacheWarning = 'Could not read saved weather: $error';
      }
    }

    try {
      final position = await _locationService.getCurrentPosition();
      final currentWeather = await _weatherService.fetchCurrentWeather(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      final cachedWeather = CachedWeather(
        weather: currentWeather,
        lastUpdated: DateTime.now(),
      );
      weather = currentWeather;
      lastUpdated = cachedWeather.lastUpdated;
      isShowingCachedWeather = false;

      try {
        await _cacheService.save(cachedWeather);
        cacheWarning = null;
      } on Exception catch (error) {
        cacheWarning = 'Weather updated, but could not save it for offline use: '
            '$error';
      }
    } on LocationAccessException catch (error) {
      locationFailure = error.failure;
      errorMessage = _messageFor(error.failure);
    } on Exception catch (error) {
      errorMessage = error.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> openAppSettings() => _locationService.openAppSettings();

  Future<bool> openLocationSettings() =>
      _locationService.openLocationSettings();

  String _messageFor(LocationFailure failure) => switch (failure) {
    LocationFailure.permissionDenied =>
      'Location permission was denied. Allow access to show your local weather.',
    LocationFailure.permissionPermanentlyDenied =>
      'Location permission is permanently denied. Enable it in app settings to continue.',
    LocationFailure.servicesDisabled =>
      'Location services are turned off. Turn them on to get local weather.',
  };
}
