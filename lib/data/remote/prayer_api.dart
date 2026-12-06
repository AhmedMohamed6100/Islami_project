import 'dart:convert';

import 'package:http/http.dart' as http;

class PrayerApiException implements Exception {
  PrayerApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// مواقيت الصلاة ليوم واحد.
class PrayerTimes {
  const PrayerTimes({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.gregorianDate,
    required this.hijriReadable,
    required this.weekdayAr,
    required this.timezone,
    required this.raw,
  });

  final String fajr;
  final String sunrise;
  final String dhuhr;
  final String asr;
  final String maghrib;
  final String isha;
  final String gregorianDate;
  final String hijriReadable;
  final String weekdayAr;
  final String timezone;
  final Map<String, dynamic> raw;

  factory PrayerTimes.fromAladhanData(Map<String, dynamic> data) {
    final timings = _asMap(data['timings']);
    final date = _asMap(data['date']);
    final hijri = _asMap(date['hijri']);
    final gregorian = _asMap(date['gregorian']);
    final meta = _asMap(data['meta']);
    final hijriMonth = _asMap(hijri['month']);
    final gregorianMonth = _asMap(gregorian['month']);
    final hijriWeekday = _asMap(hijri['weekday']);

    return PrayerTimes(
      fajr: _clean(timings['Fajr']),
      sunrise: _clean(timings['Sunrise']),
      dhuhr: _clean(timings['Dhuhr']),
      asr: _clean(timings['Asr']),
      maghrib: _clean(timings['Maghrib']),
      isha: _clean(timings['Isha']),
      gregorianDate:
          '${gregorianMonth['en']} ${gregorian['day']}, ${gregorian['year']}',
      hijriReadable: '${hijri['day']} ${hijriMonth['en']} ${hijri['year']}',
      weekdayAr: '${hijriWeekday['ar'] ?? ''}',
      timezone: '${meta['timezone'] ?? ''}',
      raw: data,
    );
  }

  factory PrayerTimes.fromCache(String payload) {
    return PrayerTimes.fromAladhanData(
      (jsonDecode(payload) as Map).cast<String, dynamic>(),
    );
  }

  String get cacheJson => jsonEncode(raw);

  static const List<String> names = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];

  String timeOf(String name) {
    switch (name) {
      case 'Fajr':
        return fajr;
      case 'Sunrise':
        return sunrise;
      case 'Dhuhr':
        return dhuhr;
      case 'Asr':
        return asr;
      case 'Maghrib':
        return maghrib;
      case 'Isha':
        return isha;
      default:
        return fajr;
    }
  }

  /// بيرجّع الوقت كـ DateTime في نفس يوم [day].
  DateTime dateTimeOf(String name, DateTime day) {
    final parts = timeOf(name).split(':');
    final hour = parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 0) : 0;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return DateTime(day.year, day.month, day.day, hour, minute);
  }

  static Map<String, dynamic> _asMap(Object? value) {
    if (value is Map) return value.cast<String, dynamic>();
    return <String, dynamic>{};
  }

  static String _clean(Object? value) {
    if (value == null) return '';
    final text = value.toString();
    final spaceIndex = text.indexOf(' ');
    return spaceIndex == -1 ? text : text.substring(0, spaceIndex);
  }
}

/// عميل API مواقيت الصلاة (Aladhan).
class PrayerApi {
  static const String _base = 'https://api.aladhan.com/v1';

  /// 5 = الهيئة المصرية العامة للمساحة.
  static const int egyptMethod = 5;

  Future<PrayerTimes> fetchToday({
    required double latitude,
    required double longitude,
    DateTime? date,
  }) async {
    final day = date ?? DateTime.now();
    final dd = day.day.toString().padLeft(2, '0');
    final mm = day.month.toString().padLeft(2, '0');
    final uri = Uri.parse('$_base/timings/$dd-$mm-${day.year}').replace(
      queryParameters: {
        'latitude': latitude.toStringAsFixed(4),
        'longitude': longitude.toStringAsFixed(4),
        'method': '$egyptMethod',
      },
    );

    late http.Response response;
    try {
      response = await http.get(uri).timeout(const Duration(seconds: 12));
    } catch (error) {
      throw PrayerApiException('مش قادر أوصل للسيرفر، اتأكد من النت');
    }

    if (response.statusCode != 200) {
      throw PrayerApiException('السيرفر رجّع خطأ ${response.statusCode}');
    }

    final body = jsonDecode(utf8.decode(response.bodyBytes));
    if (body is! Map || body['data'] is! Map) {
      throw PrayerApiException('رد السيرفر مش مفهوم');
    }
    return PrayerTimes.fromAladhanData(
      (body['data'] as Map).cast<String, dynamic>(),
    );
  }
}
