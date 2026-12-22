import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cached_weather.dart';

class WeatherCacheService {
  static const _cacheKey = 'task_4_last_successful_weather';

  Future<CachedWeather?> read() async {
    final preferences = await SharedPreferences.getInstance();
    final cachedJson = preferences.getString(_cacheKey);
    if (cachedJson == null) return null;

    final decoded = jsonDecode(cachedJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Cached weather data is invalid.');
    }
    return CachedWeather.fromJson(decoded);
  }

  Future<void> save(CachedWeather cachedWeather) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _cacheKey,
      jsonEncode(cachedWeather.toJson()),
    );
    if (!saved) {
      throw Exception('Could not save weather for offline use.');
    }
  }
}
