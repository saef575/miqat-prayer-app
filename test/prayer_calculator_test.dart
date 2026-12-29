import 'package:flutter_test/flutter_test.dart';
import 'package:miqat_prayer_app/data/cities_data.dart';
import 'package:miqat_prayer_app/models/prayer_models.dart';
import 'package:miqat_prayer_app/services/prayer_calculator.dart';

void main() {
  group('PrayerCalculator', () {
    test('calculates Riyadh prayer times in correct chronological order', () {
      final times = PrayerCalculator.calculate(
        date: DateTime(2026, 3, 21),
        latitude: 24.7136,
        longitude: 46.6753,
        method: CalculationMethod.ummAlQura,
        timeZoneOffsetHours: 3.0,
      );

      expect(times.fajr.isBefore(times.sunrise), isTrue);
      expect(times.sunrise.isBefore(times.dhuhr), isTrue);
      expect(times.dhuhr.isBefore(times.asr), isTrue);
      expect(times.asr.isBefore(times.maghrib), isTrue);
      expect(times.maghrib.isBefore(times.isha), isTrue);

      // Umm Al-Qura sets Isha exactly 90 minutes after Maghrib
      expect(
        times.isha.difference(times.maghrib),
        const Duration(minutes: 90),
      );

      // On vernal equinox in Riyadh (UTC+3), Dhuhr is around 12:00 PM
      expect(times.dhuhr.hour, 12);
      expect(times.dhuhr.minute, inInclusiveRange(0, 10));
    });

    test('computes accurate Qibla bearing for Riyadh and London', () {
      // Riyadh -> Kaaba is roughly West-Southwest (~244°)
      final riyadhQibla = PrayerCalculator.qiblaBearing(
        latitude: 24.7136,
        longitude: 46.6753,
      );
      expect(riyadhQibla, inInclusiveRange(242.0, 246.0));

      // London -> Kaaba is roughly Southeast (~119°)
      final londonQibla = PrayerCalculator.qiblaBearing(
        latitude: 51.5074,
        longitude: -0.1278,
      );
      expect(londonQibla, inInclusiveRange(117.0, 121.0));
    });

    test('computes distance from Riyadh to Kaaba (~780-810 km)', () {
      final km = PrayerCalculator.distanceToKaabaKm(
        latitude: 24.7136,
        longitude: 46.6753,
      );
      expect(km, inInclusiveRange(770.0, 820.0));
    });

    test('converts Gregorian date to valid Hijri date', () {
      final hijri = PrayerCalculator.toHijri(DateTime(2026, 12, 29));
      expect(hijri.year, 1448);
      expect(hijri.month, inInclusiveRange(1, 12));
      expect(hijri.day, inInclusiveRange(1, 30));
      expect(hijri.formatted, contains('هـ'));
    });

    test('nextPrayer identifies upcoming prayer and positive countdown', () {
      final date = DateTime(2026, 6, 15);
      final today = PrayerCalculator.calculate(
        date: date,
        latitude: 24.7136,
        longitude: 46.6753,
        timeZoneOffsetHours: 3.0,
      );
      final tomorrow = PrayerCalculator.calculate(
        date: date.add(const Duration(days: 1)),
        latitude: 24.7136,
        longitude: 46.6753,
        timeZoneOffsetHours: 3.0,
      );

      final fiveMinBeforeAsr = today.asr.subtract(const Duration(minutes: 5));
      final next = PrayerCalculator.nextPrayer(
        now: fiveMinBeforeAsr,
        today: today,
        tomorrow: tomorrow,
      );

      expect(next.prayer, PrayerType.asr);
      expect(next.remaining, const Duration(minutes: 5));
    });

    test('CitiesData includes 100+ cities and supports normalized Arabic search', () {
      expect(CitiesData.all.length, greaterThanOrEqualTo(115));

      final saudiCities = CitiesData.filter(region: CityRegion.saudi);
      expect(saudiCities.length, greaterThanOrEqualTo(50));

      // Search without hamzas or with ه instead of ة
      expect(CitiesData.filter(query: 'ابها').any((c) => c.name == 'أبها'), isTrue);
      expect(CitiesData.filter(query: 'مكه').any((c) => c.name == 'مكة المكرمة'), isTrue);
      expect(CitiesData.filter(query: 'الاحساء').any((c) => c.name.contains('الأحساء')), isTrue);
      expect(CitiesData.filter(query: 'الخرج').any((c) => c.name == 'الخرج'), isTrue);
    });
  });
}
