import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// نتيجة تحديد الموقع: الإحداثيات، وهل هي تقريبية ولا جاية من الـ GPS.
class LocationResult {
  const LocationResult({
    required this.latitude,
    required this.longitude,
    this.isApproximate = false,
  });

  final double latitude;
  final double longitude;

  /// true يعني الإحداثيات دي مش من الـ GPS، جاية من الاحتياطي (الجيزة).
  final bool isApproximate;
}

/// إحداثيات الجيزة: بنستخدمها لو الـ GPS مردّش في الوقت المحدد،
/// أو الإذن مرفوض، أو خدمة الموقع مقفولة، عشان المواقيت تشتغل برضه.
const LocationResult gizaFallback = LocationResult(
  latitude: 30.0131,
  longitude: 31.2089,
  isApproximate: true,
);

/// بيجيب موقع المستخدم، ولو حصلت أي مشكلة بيرجع إحداثيات الجيزة كتقريب
/// بدل ما يرمي exception يوقف المواقيت.
class LocationService {
  /// أقصى وقت نستنى فيه الـ GPS نفسه.
  static const Duration gpsTimeout = Duration(seconds: 8);

  /// سقف أمان: لو البلكن علّق وما احترمش الـ timeLimit.
  static const Duration hardTimeout = Duration(seconds: 12);

  static const Duration permissionTimeout = Duration(seconds: 15);

  Future<LocationResult> currentPosition() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled()
          .timeout(const Duration(seconds: 4), onTimeout: () => false);
      if (!serviceEnabled) {
        // خدمة الموقع مقفولة (شائع في المحاكي) -> الجيزة.
        return gizaFallback;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission().timeout(
          permissionTimeout,
          onTimeout: () => LocationPermission.denied,
        );
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return gizaFallback;
      }

      // high عشان المحاكي يرد بالموقع اللي متحدد في Extended controls.
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: gpsTimeout,
        ),
      ).timeout(hardTimeout);

      return LocationResult(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (_) {
      // TimeoutException أو LocationServiceDisabledException أو أي خطأ تاني.
      return gizaFallback;
    }
  }
}
