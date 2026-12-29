import 'package:material_ui/material_ui.dart';

import '../data/cities_data.dart';

enum PrayerType {
  fajr,
  sunrise,
  dhuhr,
  asr,
  maghrib,
  isha,
}

extension PrayerTypeInfo on PrayerType {
  String get arabicName {
    switch (this) {
      case PrayerType.fajr:
        return 'الفجر';
      case PrayerType.sunrise:
        return 'الشروق';
      case PrayerType.dhuhr:
        return 'الظهر';
      case PrayerType.asr:
        return 'العصر';
      case PrayerType.maghrib:
        return 'المغرب';
      case PrayerType.isha:
        return 'العشاء';
    }
  }

  IconData get icon {
    switch (this) {
      case PrayerType.fajr:
        return Icons.nights_stay_outlined;
      case PrayerType.sunrise:
        return Icons.wb_twilight_rounded;
      case PrayerType.dhuhr:
        return Icons.wb_sunny_rounded;
      case PrayerType.asr:
        return Icons.sunny_snowing;
      case PrayerType.maghrib:
        return Icons.wb_twilight;
      case PrayerType.isha:
        return Icons.dark_mode_rounded;
    }
  }

  bool get isObligatory => this != PrayerType.sunrise;
}

enum CalculationMethod {
  ummAlQura,
  muslimWorldLeague,
  egyptian,
  karachi,
  isna,
  kuwait,
  qatar,
  dubai,
}

extension CalculationMethodInfo on CalculationMethod {
  String get arabicName {
    switch (this) {
      case CalculationMethod.ummAlQura:
        return 'تقويم أم القرى (مكة المكرمة)';
      case CalculationMethod.muslimWorldLeague:
        return 'رابطة العالم الإسلامي';
      case CalculationMethod.egyptian:
        return 'الهيئة المصرية العامة للمساحة';
      case CalculationMethod.karachi:
        return 'جامعة العلوم الإسلامية (كراتشي)';
      case CalculationMethod.isna:
        return 'الجمعية الإسلامية لأمريكا الشمالية (ISNA)';
      case CalculationMethod.kuwait:
        return 'الكويت';
      case CalculationMethod.qatar:
        return 'قطر';
      case CalculationMethod.dubai:
        return 'دبي';
    }
  }

  double get fajrAngle {
    switch (this) {
      case CalculationMethod.ummAlQura:
        return 18.5;
      case CalculationMethod.muslimWorldLeague:
        return 18.0;
      case CalculationMethod.egyptian:
        return 19.5;
      case CalculationMethod.karachi:
        return 18.0;
      case CalculationMethod.isna:
        return 15.0;
      case CalculationMethod.kuwait:
        return 18.0;
      case CalculationMethod.qatar:
        return 18.0;
      case CalculationMethod.dubai:
        return 18.2;
    }
  }

  /// Either an angle for Isha, or null if fixed minutes after Maghrib.
  double? get ishaAngle {
    switch (this) {
      case CalculationMethod.ummAlQura:
      case CalculationMethod.qatar:
        return null;
      case CalculationMethod.muslimWorldLeague:
        return 17.0;
      case CalculationMethod.egyptian:
        return 17.5;
      case CalculationMethod.karachi:
        return 18.0;
      case CalculationMethod.isna:
        return 15.0;
      case CalculationMethod.kuwait:
        return 17.5;
      case CalculationMethod.dubai:
        return 18.2;
    }
  }

  /// Fixed minutes after Maghrib for methods like Umm Al-Qura (90 min).
  int? get ishaMinutesAfterMaghrib {
    switch (this) {
      case CalculationMethod.ummAlQura:
      case CalculationMethod.qatar:
        return 90;
      default:
        return null;
    }
  }
}

enum AsrMadhab {
  standard, // الشافعي والمالكي والحنبلي
  hanafi, // الحنفي
}

extension AsrMadhabInfo on AsrMadhab {
  String get arabicName {
    switch (this) {
      case AsrMadhab.standard:
        return 'الجمهور (الشافعي، المالكي، الحنبلي)';
      case AsrMadhab.hanafi:
        return 'المذهب الحنفي';
    }
  }

  int get shadowFactor => this == AsrMadhab.hanafi ? 2 : 1;
}

class CityLocation {
  const CityLocation({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
    this.region = CityRegion.world,
    this.isGps = false,
  });

  final String name;
  final String country;
  final double latitude;
  final double longitude;
  final CityRegion region;
  final bool isGps;

  String get displayLabel => country.isEmpty ? name : '$name، $country';
}

class DailyPrayerTimes {
  const DailyPrayerTimes({
    required this.date,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.midnight,
    required this.lastThirdOfNight,
  });

  final DateTime date;
  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
  final DateTime midnight;
  final DateTime lastThirdOfNight;

  DateTime timeFor(PrayerType type) {
    switch (type) {
      case PrayerType.fajr:
        return fajr;
      case PrayerType.sunrise:
        return sunrise;
      case PrayerType.dhuhr:
        return dhuhr;
      case PrayerType.asr:
        return asr;
      case PrayerType.maghrib:
        return maghrib;
      case PrayerType.isha:
        return isha;
    }
  }

  List<MapEntry<PrayerType, DateTime>> get entries => [
        MapEntry(PrayerType.fajr, fajr),
        MapEntry(PrayerType.sunrise, sunrise),
        MapEntry(PrayerType.dhuhr, dhuhr),
        MapEntry(PrayerType.asr, asr),
        MapEntry(PrayerType.maghrib, maghrib),
        MapEntry(PrayerType.isha, isha),
      ];
}

class NextPrayerInfo {
  const NextPrayerInfo({
    required this.prayer,
    required this.time,
    required this.previousTime,
    required this.remaining,
    required this.progress,
  });

  final PrayerType prayer;
  final DateTime time;
  final DateTime previousTime;
  final Duration remaining;
  final double progress;
}

class HijriDate {
  const HijriDate({
    required this.day,
    required this.month,
    required this.year,
    required this.monthName,
  });

  final int day;
  final int month;
  final int year;
  final String monthName;

  String get formatted => '$day $monthName $year هـ';
}

class PresetCities {
  static const CityLocation defaultCity = CitiesData.defaultCity;

  static const List<CityLocation> all = CitiesData.all;
}
