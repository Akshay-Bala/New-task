import 'package:flutter/foundation.dart';

import '../../data/models/current_weather.dart';
import '../../data/services/location_service.dart';
import '../../data/services/open_meteo_weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  WeatherProvider(this._locationService, this._weatherService);

  final LocationService _locationService;
  final OpenMeteoWeatherService _weatherService;

  CurrentWeather? weather;
  LocationFailure? locationFailure;
  String? errorMessage;
  bool isLoading = false;

  Future<void> loadWeather() async {
    if (isLoading) return;

    isLoading = true;
    locationFailure = null;
    errorMessage = null;
    notifyListeners();

    try {
      final position = await _locationService.getCurrentPosition();
      weather = await _weatherService.fetchCurrentWeather(
        latitude: position.latitude,
        longitude: position.longitude,
      );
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
