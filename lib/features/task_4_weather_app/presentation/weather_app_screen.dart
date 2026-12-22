import 'package:flutter/material.dart';
import 'package:productcart/core/config/colors.dart';
import 'package:productcart/core/constants/widgets/scaffold_messenger_widget.dart';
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
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(child: _buildWeatherBody(context, provider)),
    );
  }

  Widget _buildWeatherBody(BuildContext context, WeatherProvider provider) {
    final colorScheme = Theme.of(context).colorScheme;

    return RefreshIndicator(
      onRefresh: provider.refreshWeather,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverAppBar(
            floating: true,
            snap: true,
            title: const Text('Weather'),
            actions: [
              IconButton(
                tooltip: 'Use my location',
                onPressed: provider.isLoading
                    ? null
                    : () {
                        _cityController.clear();
                        provider.loadWeather();
                      },
                icon: const Icon(Icons.my_location_rounded),
              ),
              IconButton(
                tooltip: 'Refresh weather',
                onPressed: provider.isLoading ? null : provider.refreshWeather,
                icon: const Icon(Icons.refresh_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                controller: _cityController,
                textInputAction: TextInputAction.search,
                onSubmitted: provider.searchCities,
                decoration: InputDecoration(
                  hintText: 'Search a city',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: provider.isSearchingCities
                      ? const Padding(
                          padding: EdgeInsets.all(14),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : IconButton(
                          tooltip: 'Search city',
                          onPressed: () =>
                              provider.searchCities(_cityController.text),
                          icon: const Icon(Icons.arrow_forward_rounded),
                        ),
                  filled: true,
                  fillColor: colorScheme.surfaceContainerHighest,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          if (provider.citySearchError != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: _InlineNotice(
                  message: provider.citySearchError!,
                  isError: true,
                ),
              ),
            ),
          if (provider.cityResults.isNotEmpty)
            SliverToBoxAdapter(
              child: _CityResults(
                locations: provider.cityResults,
                onSelected: _selectCity,
              ),
            ),
          if (provider.report == null && provider.isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: _WeatherLoading(),
            )
          else if (provider.report == null && provider.errorMessage != null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _WeatherError(
                provider: provider,
                message: provider.errorMessage!,
              ),
            )
          else if (provider.report == null)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: _WeatherUnavailable(),
            )
          else ...[
            if (provider.isLoading)
              const SliverToBoxAdapter(
                child: LinearProgressIndicator(minHeight: 2),
              ),
            if (provider.errorMessage != null)
              SliverToBoxAdapter(
                child: _WeatherError(
                  provider: provider,
                  message: provider.errorMessage!,
                  compact: true,
                ),
              ),
            if (provider.cacheWarning != null)
              SliverToBoxAdapter(
                child: _CacheNotice(
                  message: provider.cacheWarning!,
                  isWarning: true,
                ),
              ),
            if (provider.isShowingCachedWeather &&
                provider.errorMessage == null)
              const SliverToBoxAdapter(
                child: _CacheNotice(
                  message: 'Showing saved weather while checking for updates.',
                ),
              ),
            SliverToBoxAdapter(
              child: _WeatherSummary(
                report: provider.report!,
                locationName: provider.locationName,
                lastUpdated: provider.lastUpdated,
                isCached: provider.isShowingCachedWeather,
              ),
            ),
            SliverToBoxAdapter(
              child: _ForecastSection(forecast: provider.report!.forecast),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],
        ],
      ),
    );
  }

  void _selectCity(WeatherLocation location) {
    _cityController.text = location.name;
    context.read<WeatherProvider>().loadCityWeather(location);
  }
}

class _WeatherLoading extends StatelessWidget {
  const _WeatherLoading();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_sync_outlined,
              size: 58,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 18),
            const CircularProgressIndicator(),
            const SizedBox(height: 14),
            Text(
              'Getting your local forecast',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Finding your location and today’s weather',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherUnavailable extends StatelessWidget {
  const _WeatherUnavailable();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 56,
              color: colorScheme.outline,
            ),
            const SizedBox(height: 14),
            Text(
              'Weather data is unavailable',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Pull down to refresh or search for a city.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InlineNotice extends StatelessWidget {
  const _InlineNotice({required this.message, this.isError = false});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: isError
            ? colorScheme.errorContainer
            : colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.info_outline_rounded : Icons.check_circle_outline,
            size: 18,
            color: isError
                ? colorScheme.onErrorContainer
                : colorScheme.onSecondaryContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: isError
                    ? colorScheme.onErrorContainer
                    : colorScheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CityResults extends StatelessWidget {
  const _CityResults({required this.locations, required this.onSelected});

  final List<WeatherLocation> locations;
  final ValueChanged<WeatherLocation> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final itemHeight = locations.length > 3 ? 240.0 : locations.length * 64.0;

    return SizedBox(
      height: itemHeight,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Material(
          color: colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: ListView.separated(
            itemCount: locations.length,
            separatorBuilder: (context, index) => Divider(
              height: 1,
              indent: 56,
              color: colorScheme.outlineVariant,
            ),
            itemBuilder: (context, index) {
              final location = locations[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: colorScheme.primaryContainer,
                  foregroundColor: colorScheme.onPrimaryContainer,
                  child: const Icon(Icons.location_on_rounded, size: 20),
                ),
                title: Text(location.displayName),
                subtitle: location.country == null
                    ? null
                    : Text(location.country!),
                onTap: () => onSelected(location),
              );
            },
          ),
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

    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(compact ? 12 : 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  servicesDisabled
                      ? Icons.location_disabled_outlined
                      : Icons.location_on_outlined,
                  size: compact ? 32 : 48,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  servicesDisabled
                      ? 'Location services are off'
                      : 'Weather is unavailable',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 16),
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
      AppSnackBar.show(
        context,
        type: SnackBarType.error,
        title: 'Settings unavailable',
        message: 'Could not open device settings.',
      );
    }
  }
}

class _CacheNotice extends StatelessWidget {
  const _CacheNotice({required this.message, this.isWarning = false});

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
    final today = report.forecast.isEmpty ? null : report.forecast.first;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.teal, AppColors.navy],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withValues(alpha: 0.18),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  size: 18,
                  color: AppColors.white70,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    locationName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (isCached)
                  const Icon(
                    Icons.cloud_done_outlined,
                    color: AppColors.white70,
                    size: 20,
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              _fullDate(DateTime.now()),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.white.withValues(alpha: 0.72),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${current.temperatureCelsius.round()}°',
                        style: Theme.of(context).textTheme.displayLarge
                            ?.copyWith(
                              color: AppColors.white,
                              height: 1,
                              fontWeight: FontWeight.w300,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        current.condition,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      if (today != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          'H: ${today.temperatureMaxCelsius.round()}°  '
                          'L: ${today.temperatureMinCelsius.round()}°',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.white.withValues(alpha: 0.8),
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  _weatherIcon(current.weatherCode, current.isDay),
                  size: 88,
                  color: AppColors.sun,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Divider(color: AppColors.white.withValues(alpha: 0.18), height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.update_rounded,
                  size: 16,
                  color: AppColors.white.withValues(alpha: 0.72),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    lastUpdated == null
                        ? 'Update time unavailable'
                        : 'Updated ${_formatDateTime(lastUpdated!.toLocal())}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.white.withValues(alpha: 0.78),
                    ),
                  ),
                ),
                if (isCached)
                  Text(
                    'Saved',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.white.withValues(alpha: 0.78),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ],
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
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(24),
        ),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '5-day forecast',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Icon(
                  Icons.calendar_month_outlined,
                  color: colorScheme.primary,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'A look at the days ahead',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (forecast.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Forecast is unavailable in this saved result. '
                  'Refresh while online to load it.',
                ),
              )
            else
              ...forecast.take(5).toList().asMap().entries.map((entry) {
                final index = entry.key;
                final day = entry.value;
                return _ForecastDayRow(
                  day: day,
                  label: index == 0 ? 'Today' : _weekday(day.date.weekday),
                  showDivider: index < forecast.take(5).length - 1,
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _ForecastDayRow extends StatelessWidget {
  const _ForecastDayRow({
    required this.day,
    required this.label,
    required this.showDivider,
  });

  final WeatherForecastDay day;
  final String label;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Row(
            children: [
              SizedBox(
                width: 68,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      _shortDate(day.date),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                _weatherIcon(day.weatherCode, true),
                color: colorScheme.primary,
                size: 26,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  day.condition,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                '${day.temperatureMaxCelsius.round()}°',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 30,
                child: Text(
                  '${day.temperatureMinCelsius.round()}°',
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider) Divider(height: 1, color: colorScheme.outlineVariant),
      ],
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

String _fullDate(DateTime date) {
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${_weekdayFull(date.weekday)}, ${months[date.month - 1]} '
      '${date.day}';
}

String _weekdayFull(int weekday) => switch (weekday) {
  DateTime.monday => 'Monday',
  DateTime.tuesday => 'Tuesday',
  DateTime.wednesday => 'Wednesday',
  DateTime.thursday => 'Thursday',
  DateTime.friday => 'Friday',
  DateTime.saturday => 'Saturday',
  DateTime.sunday => 'Sunday',
  _ => '',
};

String _shortDate(DateTime date) => '${date.day} ${_monthShort(date.month)}';

String _monthShort(int month) => switch (month) {
  1 => 'Jan',
  2 => 'Feb',
  3 => 'Mar',
  4 => 'Apr',
  5 => 'May',
  6 => 'Jun',
  7 => 'Jul',
  8 => 'Aug',
  9 => 'Sep',
  10 => 'Oct',
  11 => 'Nov',
  12 => 'Dec',
  _ => '',
};

IconData _weatherIcon(int code, bool isDay) {
  if (code == 0)
    return isDay ? Icons.wb_sunny_outlined : Icons.nightlight_round;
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
