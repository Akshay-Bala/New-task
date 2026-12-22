import 'package:geolocator/geolocator.dart';

enum LocationFailure {
  permissionDenied,
  permissionPermanentlyDenied,
  servicesDisabled,
}

class LocationAccessException implements Exception {
  const LocationAccessException(this.failure);

  final LocationFailure failure;
}

class LocationService {
  Future<Position> getCurrentPosition() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationAccessException(
        LocationFailure.permissionPermanentlyDenied,
      );
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.unableToDetermine) {
      throw const LocationAccessException(LocationFailure.permissionDenied);
    }

    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationAccessException(LocationFailure.servicesDisabled);
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );
    } on LocationServiceDisabledException {
      throw const LocationAccessException(LocationFailure.servicesDisabled);
    } on PermissionDeniedException {
      final currentPermission = await Geolocator.checkPermission();
      throw LocationAccessException(
        currentPermission == LocationPermission.deniedForever
            ? LocationFailure.permissionPermanentlyDenied
            : LocationFailure.permissionDenied,
      );
    }
  }

  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}
