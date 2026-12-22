import 'package:flutter/foundation.dart';

import '../../data/models/cached_weather.dart';
import '../../data/models/weather_location.dart';
import '../../data/models/weather_report.dart';
import '../../data/services/geocoding_service.dart';
import '../../data/services/location_service.dart';
import '../../data/services/open_meteo_weather_service.dart';
import '../../data/services/weather_cache_service.dart';

class WeatherProvider extends ChangeNotifier {
  WeatherProvider(
    this._locationService,
    this._weatherService,
    this._geocodingService,
    this._cacheService,
  );

  final LocationService _locationService;
  final OpenMeteoWeatherService _weatherService;
  final GeocodingService _geocodingService;
  final WeatherCacheService _cacheService;

  WeatherReport? report;
  DateTime? lastUpdated;
  LocationFailure? locationFailure;
  WeatherLocation? _selectedCity;
  String locationName = 'Your location';
  String? errorMessage;
  String? cacheWarning;
  String? citySearchError;
  bool isLoading = false;
  bool isSearchingCities = false;
  bool isShowingCachedWeather = false;
  List<WeatherLocation> cityResults = [];

  Future<void> loadWeather() async {
    if (isLoading) return;

    _citySearchGeneration++;
    isSearchingCities = false;
    cityResults = [];
    citySearchError = null;
    _selectedCity = null;
    final requestGeneration = _beginWeatherLoad();

    if (report == null) {
      try {
        final cachedWeather = await _cacheService.read();
        if (requestGeneration != _weatherRequestGeneration) return;
        if (cachedWeather != null) {
          report = cachedWeather.report;
          locationName = cachedWeather.locationName;
          lastUpdated = cachedWeather.lastUpdated;
          isShowingCachedWeather = true;
          notifyListeners();
        }
      } on Exception catch (error) {
        if (requestGeneration != _weatherRequestGeneration) return;
        cacheWarning = 'Could not read saved weather: $error';
      }
    }

    try {
      final position = await _locationService.getCurrentPosition();
      if (requestGeneration != _weatherRequestGeneration) return;
      final weatherReport = await _weatherService.fetchWeather(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      await _saveSuccessfulResult(
        requestGeneration,
        weatherReport,
        'Current location',
      );
    } on LocationAccessException catch (error) {
      if (requestGeneration != _weatherRequestGeneration) return;
      locationFailure = error.failure;
      errorMessage = _messageFor(error.failure);
    } on Exception catch (error) {
      if (requestGeneration != _weatherRequestGeneration) return;
      errorMessage = error.toString();
    } finally {
      if (requestGeneration == _weatherRequestGeneration) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> refreshWeather() async {
    if (isLoading) return;
    final selectedCity = _selectedCity;
    if (selectedCity == null) {
      await loadWeather();
    } else {
      await loadCityWeather(selectedCity);
    }
  }

  Future<void> searchCities(String query) async {
    final normalizedQuery = query.trim();
    final searchGeneration = ++_citySearchGeneration;
    cityResults = [];
    citySearchError = null;

    if (normalizedQuery.isEmpty) {
      isSearchingCities = false;
      notifyListeners();
      return;
    }

    isSearchingCities = true;
    notifyListeners();

    try {
      final results = await _geocodingService.searchCities(normalizedQuery);
      if (searchGeneration != _citySearchGeneration) return;
      cityResults = results;
      if (results.isEmpty) {
        citySearchError = 'No cities found for "$normalizedQuery".';
      }
    } on Exception catch (error) {
      if (searchGeneration != _citySearchGeneration) return;
      citySearchError = error.toString();
    } finally {
      if (searchGeneration == _citySearchGeneration) {
        isSearchingCities = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadCityWeather(WeatherLocation city) async {
    _citySearchGeneration++;
    isSearchingCities = false;
    cityResults = [];
    citySearchError = null;
    _selectedCity = city;
    final requestGeneration = _beginWeatherLoad();

    if (report == null) {
      try {
        final cachedWeather = await _cacheService.read();
        if (requestGeneration != _weatherRequestGeneration) return;
        if (cachedWeather != null) {
          report = cachedWeather.report;
          locationName = cachedWeather.locationName;
          lastUpdated = cachedWeather.lastUpdated;
          isShowingCachedWeather = true;
          notifyListeners();
        }
      } on Exception catch (error) {
        if (requestGeneration != _weatherRequestGeneration) return;
        cacheWarning = 'Could not read saved weather: $error';
      }
    }

    try {
      final weatherReport = await _weatherService.fetchWeather(
        latitude: city.latitude,
        longitude: city.longitude,
      );
      await _saveSuccessfulResult(
        requestGeneration,
        weatherReport,
        city.displayName,
      );
    } on Exception catch (error) {
      if (requestGeneration != _weatherRequestGeneration) return;
      errorMessage = error.toString();
    } finally {
      if (requestGeneration == _weatherRequestGeneration) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> openAppSettings() => _locationService.openAppSettings();

  Future<bool> openLocationSettings() =>
      _locationService.openLocationSettings();

  int _weatherRequestGeneration = 0;
  int _citySearchGeneration = 0;

  int _beginWeatherLoad() {
    isLoading = true;
    locationFailure = null;
    errorMessage = null;
    cacheWarning = null;
    isShowingCachedWeather = report != null;
    final requestGeneration = ++_weatherRequestGeneration;
    notifyListeners();
    return requestGeneration;
  }

  Future<void> _saveSuccessfulResult(
    int requestGeneration,
    WeatherReport weatherReport,
    String resultLocationName,
  ) async {
    if (requestGeneration != _weatherRequestGeneration) return;

    final cachedWeather = CachedWeather(
      report: weatherReport,
      locationName: resultLocationName,
      lastUpdated: DateTime.now(),
    );
    report = weatherReport;
    locationName = resultLocationName;
    lastUpdated = cachedWeather.lastUpdated;
    isShowingCachedWeather = false;

    try {
      await _cacheService.save(cachedWeather);
      if (requestGeneration == _weatherRequestGeneration) {
        cacheWarning = null;
      }
    } on Exception catch (error) {
      if (requestGeneration == _weatherRequestGeneration) {
        cacheWarning =
            'Weather updated, but could not save it for offline use: $error';
      }
    }
  }

  String _messageFor(LocationFailure failure) => switch (failure) {
    LocationFailure.permissionDenied =>
      'Location permission was denied. Allow access to show your local weather.',
    LocationFailure.permissionPermanentlyDenied =>
      'Location permission is permanently denied. Enable it in app settings to continue.',
    LocationFailure.servicesDisabled =>
      'Location services are turned off. Turn them on to get local weather.',
  };
}
