import 'dart:io';

class PhotoLocation {
  final File image;
  final double latitude;
  final double longitude;
  final DateTime timestamp;

  PhotoLocation({
    required this.image,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
  });

  @override
  String toString() =>
      'PhotoLocation(lat: $latitude, lon: $longitude, time: $timestamp, path: ${image.path})';
}
