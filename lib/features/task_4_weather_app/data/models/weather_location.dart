class WeatherLocation {
  const WeatherLocation({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.region,
    this.country,
  });

  final String name;
  final String? region;
  final String? country;
  final double latitude;
  final double longitude;

  String get displayName => [
    name,
    if (region != null && region!.isNotEmpty && region != name) region!,
    if (country != null && country!.isNotEmpty) country!,
  ].join(', ');

  factory WeatherLocation.fromJson(Map<String, dynamic> json) {
    return WeatherLocation(
      name: json['name'] as String,
      region: json['admin1'] as String?,
      country: json['country'] as String?,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }
}
