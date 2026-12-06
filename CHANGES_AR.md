# التعديلات (Islami_App)
- DB: lib/data/local/app_database.dart (sqflite) - السبحة والمفضلة وكاش المواقيت
- API: lib/data/remote/prayer_api.dart (Aladhan) + صوت السور من cdn.islamic.network
- GPS: lib/services/location_service.dart (geolocator) + صلاحيات الأندرويد والـ iOS
- lib/providers/prayer_provider.dart: المواقيت + الصلاة الجاية + القبلة
- lib/ui/time/widgets/prayer_card.dart: كارت المواقيت بدل الأرقام الثابتة
- lib/ui/duaa/duaa_screen.dart + assets/data/duaa.json: صفحة الأدعية (زر Duaa في تاب Time)
- sebha_screen.dart: حفظ كل تسبيحة في الـ DB + عدّاد "اليوم"
- sura_details.dart: السور غير 1/12/14 بتتشغل من النت
- main.dart, time_screen.dart, pubspec.yaml, AndroidManifest.xml, Info.plist
التشغيل: flutter pub get ثم flutter run
