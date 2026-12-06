import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data/local/app_database.dart';
import '../data/remote/prayer_api.dart';
import '../services/location_service.dart';

/// بيجيب المواقيت من الـ API بالـ GPS، ويحفظها في الـ DB عشان تشتغل أوفلاين.
class PrayerProvider extends ChangeNotifier {
  PrayerProvider();

  final PrayerApi _api = PrayerApi();
  final LocationService _location = LocationService();
  final AppDatabase _db = AppDatabase.instance;

  PrayerTimes? times;
  bool loading = false;
  String? error;
  double? latitude;
  double? longitude;

  /// true لما المواقيت تكون محسوبة على إحداثيات الجيزة التقريبية
  /// (الـ GPS مردّش أو الإذن مرفوض)، عشان الكارت ينبّه المستخدم.
  bool locationApproximate = false;

  static const double _kaabaLat = 21.4225;
  static const double _kaabaLon = 39.8262;

  Future<void> load({bool forceRefresh = false}) async {
    if (loading) return;
    loading = true;
    error = null;
    notifyListeners();

    final today = AppDatabase.dayKey(DateTime.now());

    try {
      if (!forceRefresh) {
        final cached = await _db.readPrayerCache(today);
        if (cached != null) {
          times = PrayerTimes.fromCache(cached);
          notifyListeners();
        }
      }

      // بيرجع الجيزة تلقائي لو الـ GPS فشل، فمش بيوقف هنا.
      final location = await _location.currentPosition();
      latitude = location.latitude;
      longitude = location.longitude;
      locationApproximate = location.isApproximate;

      final fresh = await _api.fetchToday(
        latitude: location.latitude,
        longitude: location.longitude,
      );
      times = fresh;
      await _db.writePrayerCache(today, fresh.cacheJson);
    } catch (e) {
      // لو عندنا بيانات محفوظة بنكمل بيها، غير كده بنعرض الرسالة.
      if (times == null) error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// الصلاة الجاية ووقتها.
  ({String name, DateTime at})? nextPrayer([DateTime? now]) {
    final current = times;
    if (current == null) return null;
    final moment = now ?? DateTime.now();

    for (final name in PrayerTimes.names) {
      final at = current.dateTimeOf(name, moment);
      if (at.isAfter(moment)) return (name: name, at: at);
    }

    final tomorrow = moment.add(const Duration(days: 1));
    return (name: 'Fajr', at: current.dateTimeOf('Fajr', tomorrow));
  }

  String nextPrayerLabel([DateTime? now]) {
    final next = nextPrayer(now);
    if (next == null) return '';
    final moment = now ?? DateTime.now();
    final diff = next.at.difference(moment);
    final hours = diff.inHours;
    final minutes = diff.inMinutes.remainder(60);
    final text = hours > 0 ? '$hours س $minutes د' : '$minutes د';
    return '${arabicName(next.name)} - $text';
  }

  /// اتجاه القبلة بالدرجات من الشمال.
  double? get qiblaBearing {
    final lat = latitude;
    final lon = longitude;
    if (lat == null || lon == null) return null;
    final phiK = _kaabaLat * math.pi / 180;
    final phi = lat * math.pi / 180;
    final deltaLon = (_kaabaLon - lon) * math.pi / 180;
    final y = math.sin(deltaLon);
    final x =
        math.cos(phi) * math.tan(phiK) - math.sin(phi) * math.cos(deltaLon);
    final bearing = math.atan2(y, x) * 180 / math.pi;
    return (bearing + 360) % 360;
  }

  static String arabicName(String name) {
    switch (name) {
      case 'Fajr':
        return 'الفجر';
      case 'Dhuhr':
        return 'الظهر';
      case 'Asr':
        return 'العصر';
      case 'Maghrib':
        return 'المغرب';
      case 'Isha':
        return 'العشاء';
      default:
        return name;
    }
  }
}
