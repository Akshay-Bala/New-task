import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/current_weather.dart';
import '../data/services/location_service.dart';
import '../data/services/open_meteo_weather_service.dart';
import 'providers/weather_provider.dart';

class WeatherAppScreen extends StatelessWidget {
  const WeatherAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          WeatherProvider(LocationService(), OpenMeteoWeatherService())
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
    if (provider.isLoading) {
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

    if (provider.errorMessage != null) {
      return _WeatherError(
        provider: provider,
        message: provider.errorMessage!,
      );
    }

    final weather = provider.weather;
    if (weather == null) {
      return const Center(child: Text('Weather data is unavailable.'));
    }

    return _WeatherDisplay(weather: weather);
  }
}

class _WeatherError extends StatelessWidget {
  const _WeatherError({
    required this.provider,
    required this.message,
  });

  final WeatherProvider provider;
  final String message;

  @override
  Widget build(BuildContext context) {
    final failure = provider.locationFailure;
    final isPermanentlyDenied =
        failure == LocationFailure.permissionPermanentlyDenied;
    final servicesDisabled = failure == LocationFailure.servicesDisabled;
    final settingsAction = isPermanentlyDenied || servicesDisabled;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              servicesDisabled
                  ? Icons.location_disabled_outlined
                  : Icons.location_on_outlined,
              size: 48,
            ),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open settings.')),
      );
    }
  }
}

class _WeatherDisplay extends StatelessWidget {
  const _WeatherDisplay({required this.weather});

  final CurrentWeather weather;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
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
              ],
            ),
          ),
        ),
      ),
    );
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
