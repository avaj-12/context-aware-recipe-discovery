import 'package:dartz/dartz.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import '../error/failures.dart';
import '../utils/cuisine_map.dart';

class LocationService {
  Future<Either<LocationFailure, String>> getCuisineForCurrentLocation() async {
    try {
      final permission = await _checkAndRequestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const Left(LocationFailure('Location permission denied'));
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
      );

      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isEmpty) {
        return const Left(LocationFailure('Could not determine location'));
      }

      final countryCode = placemarks.first.isoCountryCode ?? '';
      return Right(CuisineMap.fromCountryCode(countryCode));
    } catch (e) {
      return Left(LocationFailure(e.toString()));
    }
  }

  Future<LocationPermission> _checkAndRequestPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return LocationPermission.denied;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission;
  }
}
