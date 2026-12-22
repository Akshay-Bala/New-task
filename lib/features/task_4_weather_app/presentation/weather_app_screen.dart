import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/current_weather.dart';
import '../data/services/location_service.dart';
import '../data/services/open_meteo_weather_service.dart';
import '../data/services/weather_cache_service.dart';
import 'providers/weather_provider.dart';

class WeatherAppScreen extends StatelessWidget {
  const WeatherAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          WeatherProvider(
            LocationService(),
            OpenMeteoWeatherService(),
            WeatherCacheService(),
          )
            ..loadWeather(),
      child: const _WeatherContent(),
    );
  }
}

class _WeatherContent extends StatelessWidget {
  const _WeatherContent();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Local Weather'),
        actions: [
          IconButton(
            tooltip: 'Refresh weather',
            onPressed: provider.isLoading ? null : provider.loadWeather,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(context, provider),
    );
  }

  Widget _buildBody(BuildContext context, WeatherProvider provider) {
    if (provider.weather == null && provider.isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Getting your location and current weather...'),
          ],
        ),
      );
    }

    final weather = provider.weather;
    if (weather == null && provider.errorMessage != null) {
      return RefreshIndicator(
        onRefresh: provider.loadWeather,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 120),
            _WeatherError(
              provider: provider,
              message: provider.errorMessage!,
            ),
          ],
        ),
      );
    }

    if (weather == null) {
      return const Center(child: Text('Weather data is unavailable.'));
    }

    return RefreshIndicator(
      onRefresh: provider.loadWeather,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (provider.isLoading) const LinearProgressIndicator(),
          if (provider.errorMessage != null)
            _WeatherError(
              provider: provider,
              message: provider.errorMessage!,
              compact: true,
            ),
          if (provider.cacheWarning != null)
            _CacheNotice(
              message: provider.cacheWarning!,
              isWarning: true,
            ),
          if (provider.isShowingCachedWeather &&
              provider.errorMessage == null)
            const _CacheNotice(
              message: 'Showing saved weather while checking for updates.',
            ),
          _WeatherDisplay(
            weather: weather,
            lastUpdated: provider.lastUpdated,
            isCached: provider.isShowingCachedWeather,
          ),
        ],
      ),
    );
  }
}

class _WeatherError extends StatelessWidget {
  const _WeatherError({
    required this.provider,
    required this.message,
    this.compact = false,
  });

  final WeatherProvider provider;
  final String message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final failure = provider.locationFailure;
    final isPermanentlyDenied =
        failure == LocationFailure.permissionPermanentlyDenied;
    final servicesDisabled = failure == LocationFailure.servicesDisabled;
    final settingsAction = isPermanentlyDenied || servicesDisabled;

    return Card(
      margin: EdgeInsets.all(compact ? 12 : 24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              servicesDisabled
                  ? Icons.location_disabled_outlined
                  : Icons.location_on_outlined,
              size: compact ? 32 : 48,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => settingsAction
                  ? _openSettings(context, provider, servicesDisabled)
                  : provider.loadWeather(),
              child: Text(
                settingsAction
                    ? servicesDisabled
                          ? 'Location settings'
                          : 'App settings'
                    : 'Try again',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openSettings(
    BuildContext context,
    WeatherProvider provider,
    bool servicesDisabled,
  ) async {
    final opened = servicesDisabled
        ? await provider.openLocationSettings()
        : await provider.openAppSettings();
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open settings.')));
    }
  }
}

class _CacheNotice extends StatelessWidget {
  const _CacheNotice({
    required this.message,
    this.isWarning = false,
  });

  final String message;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Material(
        color: isWarning
            ? colorScheme.errorContainer
            : colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isWarning
                  ? colorScheme.onErrorContainer
                  : colorScheme.onSecondaryContainer,
            ),
          ),
        ),
      ),
    );
  }
}

class _WeatherDisplay extends StatelessWidget {
  const _WeatherDisplay({
    required this.weather,
    required this.lastUpdated,
    required this.isCached,
  });

  final CurrentWeather weather;
  final DateTime? lastUpdated;
  final bool isCached;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _iconFor(weather),
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 20),
                Text(
                  '${weather.temperatureCelsius.toStringAsFixed(1)} °C',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 8),
                Text(
                  weather.condition,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(weather.isDay ? 'Daytime' : 'Nighttime'),
                const SizedBox(height: 16),
                Text(
                  lastUpdated == null
                      ? 'Last updated time unavailable'
                      : 'Last updated ${_formatDateTime(lastUpdated!.toLocal())}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (isCached) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Offline cached result',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDateTime(DateTime value) {
    String twoDigits(int number) => number.toString().padLeft(2, '0');

    return '${value.year}-${twoDigits(value.month)}-${twoDigits(value.day)} '
        '${twoDigits(value.hour)}:${twoDigits(value.minute)}';
  }

  IconData _iconFor(CurrentWeather weather) {
    final code = weather.weatherCode;
    if (code == 0) {
      return weather.isDay ? Icons.wb_sunny_outlined : Icons.nightlight_round;
    }
    if (code >= 95) return Icons.thunderstorm;
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
      return Icons.ac_unit;
    }
    if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) {
      return Icons.water_drop_outlined;
    }
    return Icons.cloud_outlined;
  }
}
