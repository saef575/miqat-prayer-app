import 'dart:math' as math;

import '../models/prayer_models.dart';

/// Pure-Dart astronomical calculator for Islamic prayer times, Qibla bearing,
/// distance to Kaaba, and Hijri calendar conversion.
class PrayerCalculator {
  static const double kaabaLatitude = 21.422487;
  static const double kaabaLongitude = 39.826206;

  static const List<String> _hijriMonths = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  static const List<String> _gregorianMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static const List<String> _arabicWeekdays = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  /// Calculates daily prayer times for a given [date] and geographic location.
  /// [timeZoneOffsetHours] defaults to the local device timezone offset.
  static DailyPrayerTimes calculate({
    required DateTime date,
    required double latitude,
    required double longitude,
    CalculationMethod method = CalculationMethod.ummAlQura,
    AsrMadhab madhab = AsrMadhab.standard,
    double? timeZoneOffsetHours,
  }) {
    final day = DateTime(date.year, date.month, date.day);
    final tzOffset = timeZoneOffsetHours ??
        (day.timeZoneOffset.inMinutes / 60.0);

    final jd = _julianDate(day.year, day.month, day.day) - longitude / 360.0;

    // Initial estimates (as fractions of a 24-hour day)
    var fajr = 5.0 / 24.0;
    var sunrise = 6.0 / 24.0;
    var dhuhr = 12.0 / 24.0;
    var asr = 13.0 / 24.0;
    var maghrib = 18.0 / 24.0;
    var isha = 19.0 / 24.0;

    // Two iterations converge to sub-second astronomical precision
    for (var i = 0; i < 2; i++) {
      fajr = _sunAngleTime(
        jd: jd + fajr,
        angle: method.fajrAngle,
        latitude: latitude,
        counterClockwise: true,
      );
      sunrise = _sunAngleTime(
        jd: jd + sunrise,
        angle: 0.833,
        latitude: latitude,
        counterClockwise: true,
      );
      dhuhr = _midDay(jd + dhuhr);
      asr = _asrTime(
        jd: jd + asr,
        factor: madhab.shadowFactor,
        latitude: latitude,
      );
      maghrib = _sunAngleTime(
        jd: jd + maghrib,
        angle: 0.833,
        latitude: latitude,
        counterClockwise: false,
      );
      if (method.ishaAngle != null) {
        isha = _sunAngleTime(
          jd: jd + isha,
          angle: method.ishaAngle!,
          latitude: latitude,
          counterClockwise: false,
        );
      } else {
        isha = maghrib + (method.ishaMinutesAfterMaghrib ?? 90) / 60.0;
      }

      // Normalize to day fractions for next pass
      fajr /= 24.0;
      sunrise /= 24.0;
      dhuhr /= 24.0;
      asr /= 24.0;
      maghrib /= 24.0;
      isha /= 24.0;
    }

    // Convert day fractions to local hours
    final adjust = tzOffset - longitude / 15.0;
    final fajrHours = fajr * 24.0 + adjust;
    final sunriseHours = sunrise * 24.0 + adjust;
    final dhuhrHours = dhuhr * 24.0 + adjust;
    final asrHours = asr * 24.0 + adjust;
    final maghribHours = maghrib * 24.0 + adjust;
    final ishaHours = method.ishaAngle != null
        ? isha * 24.0 + adjust
        : maghribHours + (method.ishaMinutesAfterMaghrib ?? 90) / 60.0;

    final fajrDt = _hoursToDateTime(day, fajrHours);
    final sunriseDt = _hoursToDateTime(day, sunriseHours);
    final dhuhrDt = _hoursToDateTime(day, dhuhrHours);
    final asrDt = _hoursToDateTime(day, asrHours);
    final maghribDt = _hoursToDateTime(day, maghribHours);
    final ishaDt = _hoursToDateTime(day, ishaHours);

    // Next day's Fajr for Islamic midnight & last third of night
    final tomorrowFajr = fajrDt.add(const Duration(days: 1));
    final nightDuration = tomorrowFajr.difference(maghribDt);
    final midnightDt = maghribDt.add(
      Duration(seconds: (nightDuration.inSeconds / 2).round()),
    );
    final lastThirdDt = maghribDt.add(
      Duration(seconds: ((nightDuration.inSeconds * 2) / 3).round()),
    );

    return DailyPrayerTimes(
      date: day,
      fajr: fajrDt,
      sunrise: sunriseDt,
      dhuhr: dhuhrDt,
      asr: asrDt,
      maghrib: maghribDt,
      isha: ishaDt,
      midnight: midnightDt,
      lastThirdOfNight: lastThirdDt,
    );
  }

  /// Determines the upcoming prayer, countdown duration, and elapsed progress.
  static NextPrayerInfo nextPrayer({
    required DateTime now,
    required DailyPrayerTimes today,
    required DailyPrayerTimes tomorrow,
  }) {
    final entries = today.entries;
    for (var i = 0; i < entries.length; i++) {
      if (now.isBefore(entries[i].value)) {
        final next = entries[i];
        final prevTime = i == 0
            ? today.isha.subtract(const Duration(days: 1))
            : entries[i - 1].value;
        final total = next.value.difference(prevTime).inSeconds;
        final elapsed = now.difference(prevTime).inSeconds;
        final progress = total > 0 ? (elapsed / total).clamp(0.0, 1.0) : 0.0;
        return NextPrayerInfo(
          prayer: next.key,
          time: next.value,
          previousTime: prevTime,
          remaining: next.value.difference(now),
          progress: progress,
        );
      }
    }

    // After Isha -> next prayer is tomorrow's Fajr
    final total = tomorrow.fajr.difference(today.isha).inSeconds;
    final elapsed = now.difference(today.isha).inSeconds;
    final progress = total > 0 ? (elapsed / total).clamp(0.0, 1.0) : 0.0;
    return NextPrayerInfo(
      prayer: PrayerType.fajr,
      time: tomorrow.fajr,
      previousTime: today.isha,
      remaining: tomorrow.fajr.difference(now),
      progress: progress,
    );
  }

  /// Calculates the Qibla direction in degrees clockwise from True North (0..360).
  static double qiblaBearing({
    required double latitude,
    required double longitude,
  }) {
    final lat1 = _degToRad(latitude);
    final lat2 = _degToRad(kaabaLatitude);
    final dLon = _degToRad(kaabaLongitude - longitude);

    final y = math.sin(dLon) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
    final bearing = _radToDeg(math.atan2(y, x));
    return (bearing + 360.0) % 360.0;
  }

  /// Calculates great-circle distance to the Kaaba in kilometers.
  static double distanceToKaabaKm({
    required double latitude,
    required double longitude,
  }) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(kaabaLatitude - latitude);
    final dLon = _degToRad(kaabaLongitude - longitude);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degToRad(latitude)) *
            math.cos(_degToRad(kaabaLatitude)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  /// Converts a Gregorian [date] to a Hijri date using the Kuwaiti algorithm
  /// with optional [dayOffset] (-2..+2) for local moon sighting alignment.
  static HijriDate toHijri(DateTime date, {int dayOffset = 0}) {
    final adjusted = date.add(Duration(days: dayOffset));
    var day = adjusted.day.toDouble();
    var month = adjusted.month.toDouble();
    var year = adjusted.year.toDouble();

    var m = month + 1;
    var y = year;
    if (m < 3) {
      y -= 1;
      m += 12;
    }

    var a = (y / 100.0).floor();
    var b = 2 - a + (a / 4.0).floor();
    if (y < 1583) b = 0;
    if (y == 1582) {
      if (m > 10) b = -10;
      if (m == 10) {
        b = 0;
        if (day > 4) b = -10;
      }
    }

    final jd = (365.25 * (y + 4716)).floor() +
        (30.6001 * m).floor() +
        day +
        b -
        1524;

    const iYear = 10631.0 / 30.0;
    const epochAstro = 1948084.0;
    const shift1 = 8.01 / 60.0;

    var z = jd - epochAstro;
    final cyc = (z / 10631.0).floor();
    z = z - 10631 * cyc;
    final j = ((z - shift1) / iYear).floor();
    final iy = 30 * cyc + j;
    z = z - (j * iYear + shift1).floor();
    var im = ((z + 28.5001) / 29.5).floor();
    if (im == 13) im = 12;
    final id = (z - (29.5001 * im - 29).floor()).toInt();

    final safeMonth = im.clamp(1, 12);
    final safeDay = id.clamp(1, 30);

    return HijriDate(
      day: safeDay,
      month: safeMonth,
      year: iy,
      monthName: _hijriMonths[safeMonth - 1],
    );
  }

  static String formatGregorianArabic(DateTime date) {
    final weekday = _arabicWeekdays[date.weekday - 1];
    final month = _gregorianMonths[date.month - 1];
    return '$weekday، ${date.day} $month ${date.year} م';
  }

  static String formatTime12hArabic(DateTime time) {
    final hour24 = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = hour24 >= 12 ? 'م' : 'ص';
    var hour12 = hour24 % 12;
    if (hour12 == 0) hour12 = 12;
    return '$hour12:$minute $period';
  }

  static String formatCountdown(Duration duration) {
    final totalSeconds = duration.inSeconds.clamp(0, 86400 * 2);
    final hours = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  // --- Internal Astronomical Helpers ---

  static double _julianDate(int year, int month, int day) {
    var y = year;
    var m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524.5;
  }

  static ({double declination, double equationOfTime}) _sunPosition(double jd) {
    final d = jd - 2451545.0;
    final g = _fixAngle(357.529 + 0.98560028 * d);
    final q = _fixAngle(280.459 + 0.98564736 * d);
    final l = _fixAngle(
      q + 1.915 * _dsin(g) + 0.020 * _dsin(2 * g),
    );

    final e = 23.439 - 0.00000036 * d;
    final ra = _datan2(_dcos(e) * _dsin(l), _dcos(l)) / 15.0;
    final eqt = q / 15.0 - _fixHour(ra);
    final decl = _dasin(_dsin(e) * _dsin(l));

    return (declination: decl, equationOfTime: eqt);
  }

  static double _midDay(double jd) {
    final eqt = _sunPosition(jd).equationOfTime;
    return _fixHour(12.0 - eqt);
  }

  static double _sunAngleTime({
    required double jd,
    required double angle,
    required double latitude,
    required bool counterClockwise,
  }) {
    final decl = _sunPosition(jd).declination;
    final noon = _midDay(jd);
    final cosVal = (-_dsin(angle) - _dsin(decl) * _dsin(latitude)) /
        (_dcos(decl) * _dcos(latitude));
    final clamped = cosVal.clamp(-1.0, 1.0);
    final t = (1.0 / 15.0) * _dacos(clamped);
    return noon + (counterClockwise ? -t : t);
  }

  static double _asrTime({
    required double jd,
    required int factor,
    required double latitude,
  }) {
    final decl = _sunPosition(jd).declination;
    final angle = -_darccot(factor + _dtan((latitude - decl).abs()));
    return _sunAngleTime(
      jd: jd,
      angle: angle,
      latitude: latitude,
      counterClockwise: false,
    );
  }

  static DateTime _hoursToDateTime(DateTime day, double hours) {
    final normalized = _fixHour(hours);
    final totalMinutes = (normalized * 60.0).round();
    final h = (totalMinutes ~/ 60) % 24;
    final m = totalMinutes % 60;
    return DateTime(day.year, day.month, day.day, h, m);
  }

  static double _degToRad(double d) => d * math.pi / 180.0;
  static double _radToDeg(double r) => r * 180.0 / math.pi;
  static double _dsin(double d) => math.sin(_degToRad(d));
  static double _dcos(double d) => math.cos(_degToRad(d));
  static double _dtan(double d) => math.tan(_degToRad(d));
  static double _dasin(double x) => _radToDeg(math.asin(x.clamp(-1.0, 1.0)));
  static double _dacos(double x) => _radToDeg(math.acos(x.clamp(-1.0, 1.0)));
  static double _datan2(double y, double x) => _radToDeg(math.atan2(y, x));
  static double _darccot(double x) => _radToDeg(math.atan(1.0 / x));

  static double _fixAngle(double a) {
    var result = a - 360.0 * (a / 360.0).floor();
    if (result < 0) result += 360.0;
    return result;
  }

  static double _fixHour(double h) {
    var result = h - 24.0 * (h / 24.0).floor();
    if (result < 0) result += 24.0;
    return result;
  }
}
