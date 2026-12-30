/// Status of an obligatory prayer in the daily private habit tracker.
enum PrayerLogStatus {
  none,
  onTime,
  congregation,
}

extension PrayerLogStatusInfo on PrayerLogStatus {
  String get arabicLabel {
    switch (this) {
      case PrayerLogStatus.none:
        return 'لم تُسجّل';
      case PrayerLogStatus.onTime:
        return 'في وقتها';
      case PrayerLogStatus.congregation:
        return 'جماعة';
    }
  }

  bool get isCompleted => this != PrayerLogStatus.none;

  PrayerLogStatus get next {
    switch (this) {
      case PrayerLogStatus.none:
        return PrayerLogStatus.onTime;
      case PrayerLogStatus.onTime:
        return PrayerLogStatus.congregation;
      case PrayerLogStatus.congregation:
        return PrayerLogStatus.none;
    }
  }
}

/// The 12 Sunnah Rawatib ("House in Paradise") plus Duha and Witr.
enum SunnahPrayer {
  fajrBefore2,
  dhuhrBefore4,
  dhuhrAfter2,
  maghribAfter2,
  ishaAfter2,
  duha,
  witr,
}

extension SunnahPrayerInfo on SunnahPrayer {
  String get arabicName {
    switch (this) {
      case SunnahPrayer.fajrBefore2:
        return 'سنة الفجر القبلية';
      case SunnahPrayer.dhuhrBefore4:
        return 'سنة الظهر القبلية';
      case SunnahPrayer.dhuhrAfter2:
        return 'سنة الظهر البعدية';
      case SunnahPrayer.maghribAfter2:
        return 'سنة المغرب البعدية';
      case SunnahPrayer.ishaAfter2:
        return 'سنة العشاء البعدية';
      case SunnahPrayer.duha:
        return 'صلاة الضحى';
      case SunnahPrayer.witr:
        return 'صلاة الوتر';
    }
  }

  int get rakahCount {
    switch (this) {
      case SunnahPrayer.fajrBefore2:
        return 2;
      case SunnahPrayer.dhuhrBefore4:
        return 4;
      case SunnahPrayer.dhuhrAfter2:
        return 2;
      case SunnahPrayer.maghribAfter2:
        return 2;
      case SunnahPrayer.ishaAfter2:
        return 2;
      case SunnahPrayer.duha:
        return 2;
      case SunnahPrayer.witr:
        return 1;
    }
  }

  bool get isRawatib =>
      this != SunnahPrayer.duha && this != SunnahPrayer.witr;
}
