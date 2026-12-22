import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/weather_forecast_day.dart';
import '../data/models/weather_location.dart';
import '../data/models/weather_report.dart';
import '../data/services/geocoding_service.dart';
import '../data/services/location_service.dart';
import '../data/services/open_meteo_weather_service.dart';
import '../data/services/weather_cache_service.dart';
import 'providers/weather_provider.dart';

class WeatherAppScreen extends StatelessWidget {
  const WeatherAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WeatherProvider(
        LocationService(),
        OpenMeteoWeatherService(),
        GeocodingService(),
        WeatherCacheService(),
      )..loadWeather(),
      child: const _WeatherContent(),
    );
  }
}

class _WeatherContent extends StatefulWidget {
  const _WeatherContent();

  @override
  State<_WeatherContent> createState() => _WeatherContentState();
}

class _WeatherContentState extends State<_WeatherContent> {
  final TextEditingController _cityController = TextEditingController();

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Local Weather'),
        actions: [
          IconButton(
            tooltip: 'Refresh weather',
            onPressed: provider.isLoading ? null : provider.refreshWeather,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cityController,
                    textInputAction: TextInputAction.search,
                    onSubmitted: provider.searchCities,
                    decoration: const InputDecoration(
                      hintText: 'Search by city',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Search city',
                  onPressed: provider.isSearchingCities
                      ? null
                      : () => provider.searchCities(_cityController.text),
                  icon: provider.isSearchingCities
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.search),
                ),
                IconButton(
                  tooltip: 'Use my location',
                  onPressed: provider.isLoading
                      ? null
                      : () {
                          _cityController.clear();
                          provider.loadWeather();
                        },
                  icon: const Icon(Icons.my_location),
                ),
              ],
            ),
          ),
          if (provider.citySearchError != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  provider.citySearchError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
          if (provider.cityResults.isNotEmpty)
            _CityResults(
              locations: provider.cityResults,
              onSelected: _selectCity,
            ),
          Expanded(child: _buildWeatherBody(provider)),
        ],
      ),
    );
  }

  Widget _buildWeatherBody(WeatherProvider provider) {
    if (provider.report == null && provider.isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading current weather and forecast...'),
          ],
        ),
      );
    }

    final report = provider.report;
    if (report == null && provider.errorMessage != null) {
      return RefreshIndicator(
        onRefresh: provider.refreshWeather,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 100),
            if (provider.cacheWarning != null)
              _CacheNotice(message: provider.cacheWarning!, isWarning: true),
            _WeatherError(provider: provider, message: provider.errorMessage!),
          ],
        ),
      );
    }

    if (report == null) {
      return const Center(child: Text('Weather data is unavailable.'));
    }

    return RefreshIndicator(
      onRefresh: provider.refreshWeather,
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
            _CacheNotice(message: provider.cacheWarning!, isWarning: true),
          if (provider.isShowingCachedWeather && provider.errorMessage == null)
            const _CacheNotice(
              message: 'Showing saved weather while checking for updates.',
            ),
          _WeatherSummary(
            report: report,
            locationName: provider.locationName,
            lastUpdated: provider.lastUpdated,
            isCached: provider.isShowingCachedWeather,
          ),
          _ForecastSection(forecast: report.forecast),
        ],
      ),
    );
  }

  void _selectCity(WeatherLocation location) {
    _cityController.text = location.name;
    context.read<WeatherProvider>().loadCityWeather(location);
  }
}

class _CityResults extends StatelessWidget {
  const _CityResults({
    required this.locations,
    required this.onSelected,
  });

  final List<WeatherLocation> locations;
  final ValueChanged<WeatherLocation> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: locations.length * 64.0,
      child: Card(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: ListView.separated(
          itemCount: locations.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final location = locations[index];
            return ListTile(
              dense: true,
              leading: const Icon(Icons.location_city),
              title: Text(location.displayName),
              onTap: () => onSelected(location),
            );
          },
        ),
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
    final permanentlyDenied =
        failure == LocationFailure.permissionPermanentlyDenied;
    final servicesDisabled = failure == LocationFailure.servicesDisabled;
    final settingsAction = permanentlyDenied || servicesDisabled;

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
                  : provider.refreshWeather(),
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

class _WeatherSummary extends StatelessWidget {
  const _WeatherSummary({
    required this.report,
    required this.locationName,
    required this.lastUpdated,
    required this.isCached,
  });

  final WeatherReport report;
  final String locationName;
  final DateTime? lastUpdated;
  final bool isCached;

  @override
  Widget build(BuildContext context) {
    final current = report.current;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            children: [
              Text(
                locationName,
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Icon(
                _weatherIcon(current.weatherCode, current.isDay),
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                '${current.temperatureCelsius.toStringAsFixed(1)} °C',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 8),
              Text(
                current.condition,
                style: Theme.of(context).textTheme.titleMedium,
              ),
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
    );
  }
}

class _ForecastSection extends StatelessWidget {
  const _ForecastSection({required this.forecast});

  final List<WeatherForecastDay> forecast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '5-day forecast',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              if (forecast.isEmpty)
                const Text(
                  'Forecast is unavailable in this saved result. '
                  'Refresh while online to load it.',
                )
              else
                SizedBox(
                  height: 152,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: forecast.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      return _ForecastDayCard(day: forecast[index]);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ForecastDayCard extends StatelessWidget {
  const _ForecastDayCard({required this.day});

  final WeatherForecastDay day;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      child: Card(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text(_weekday(day.date.weekday)),
              Icon(_weatherIcon(day.weatherCode, true), size: 24),
              Text(
                '${day.temperatureMaxCelsius.round()}° / '
                '${day.temperatureMinCelsius.round()}°',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              Text(
                day.condition,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _weekday(int weekday) => switch (weekday) {
  DateTime.monday => 'Mon',
  DateTime.tuesday => 'Tue',
  DateTime.wednesday => 'Wed',
  DateTime.thursday => 'Thu',
  DateTime.friday => 'Fri',
  DateTime.saturday => 'Sat',
  DateTime.sunday => 'Sun',
  _ => '',
};

IconData _weatherIcon(int code, bool isDay) {
  if (code == 0) return isDay ? Icons.wb_sunny_outlined : Icons.nightlight_round;
  if (code >= 95) return Icons.thunderstorm;
  if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
    return Icons.ac_unit;
  }
  if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) {
    return Icons.water_drop_outlined;
  }
  return Icons.cloud_outlined;
}

String _formatDateTime(DateTime value) {
  String twoDigits(int number) => number.toString().padLeft(2, '0');

  return '${value.year}-${twoDigits(value.month)}-${twoDigits(value.day)} '
      '${twoDigits(value.hour)}:${twoDigits(value.minute)}';
}
