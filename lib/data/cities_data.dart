import '../models/prayer_models.dart';

enum CityRegion {
  all,
  saudi,
  gulf,
  arab,
  world,
}

extension CityRegionInfo on CityRegion {
  String get arabicLabel {
    switch (this) {
      case CityRegion.all:
        return 'الكل';
      case CityRegion.saudi:
        return 'السعودية';
      case CityRegion.gulf:
        return 'الخليج';
      case CityRegion.arab:
        return 'العالم العربي';
      case CityRegion.world:
        return 'عالمي';
    }
  }
}

class CitiesData {
  static const CityLocation defaultCity = CityLocation(
    name: 'الرياض',
    country: 'السعودية',
    region: CityRegion.saudi,
    latitude: 24.7136,
    longitude: 46.6753,
  );

  /// Normalizes Arabic text so searching without hamzas/tashkeel or with ه/ة matches seamlessly.
  static String normalizeArabic(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
        .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي');
  }

  static List<CityLocation> filter({
    String query = '',
    CityRegion region = CityRegion.all,
  }) {
    final normalizedQuery = normalizeArabic(query);
    return all.where((city) {
      if (region != CityRegion.all && city.region != region) {
        return false;
      }
      if (normalizedQuery.isEmpty) return true;
      final haystack = normalizeArabic('${city.name} ${city.country}');
      return haystack.contains(normalizedQuery);
    }).toList();
  }

  static const List<CityLocation> all = [
    // ================= السعودية (52 مدينة ومحافظة) =================
    CityLocation(name: 'مكة المكرمة', country: 'السعودية', region: CityRegion.saudi, latitude: 21.4225, longitude: 39.8262),
    CityLocation(name: 'المدينة المنورة', country: 'السعودية', region: CityRegion.saudi, latitude: 24.4672, longitude: 39.6112),
    defaultCity,
    CityLocation(name: 'جدة', country: 'السعودية', region: CityRegion.saudi, latitude: 21.4858, longitude: 39.1925),
    CityLocation(name: 'الدمام', country: 'السعودية', region: CityRegion.saudi, latitude: 26.4207, longitude: 50.0888),
    CityLocation(name: 'الخبر', country: 'السعودية', region: CityRegion.saudi, latitude: 26.2172, longitude: 50.1971),
    CityLocation(name: 'الظهران', country: 'السعودية', region: CityRegion.saudi, latitude: 26.2361, longitude: 50.0393),
    CityLocation(name: 'الأحساء (الهفوف)', country: 'السعودية', region: CityRegion.saudi, latitude: 25.3833, longitude: 49.5833),
    CityLocation(name: 'القطيف', country: 'السعودية', region: CityRegion.saudi, latitude: 26.5196, longitude: 50.0115),
    CityLocation(name: 'الجبيل', country: 'السعودية', region: CityRegion.saudi, latitude: 27.0174, longitude: 49.6225),
    CityLocation(name: 'حفر الباطن', country: 'السعودية', region: CityRegion.saudi, latitude: 28.4328, longitude: 45.9708),
    CityLocation(name: 'الخفجي', country: 'السعودية', region: CityRegion.saudi, latitude: 28.4391, longitude: 48.4913),
    CityLocation(name: 'بقيق', country: 'السعودية', region: CityRegion.saudi, latitude: 25.9371, longitude: 49.6776),
    CityLocation(name: 'النعيرية', country: 'السعودية', region: CityRegion.saudi, latitude: 27.4694, longitude: 48.4875),
    CityLocation(name: 'الطائف', country: 'السعودية', region: CityRegion.saudi, latitude: 21.2703, longitude: 40.4158),
    CityLocation(name: 'ينبع', country: 'السعودية', region: CityRegion.saudi, latitude: 24.0895, longitude: 38.0618),
    CityLocation(name: 'العلا', country: 'السعودية', region: CityRegion.saudi, latitude: 26.6085, longitude: 37.9232),
    CityLocation(name: 'رابغ', country: 'السعودية', region: CityRegion.saudi, latitude: 22.7986, longitude: 39.0349),
    CityLocation(name: 'القنفذة', country: 'السعودية', region: CityRegion.saudi, latitude: 19.1264, longitude: 41.0789),
    CityLocation(name: 'الليث', country: 'السعودية', region: CityRegion.saudi, latitude: 20.1500, longitude: 40.2667),
    CityLocation(name: 'بريدة (القصيم)', country: 'السعودية', region: CityRegion.saudi, latitude: 26.3260, longitude: 43.9750),
    CityLocation(name: 'عنيزة', country: 'السعودية', region: CityRegion.saudi, latitude: 26.0840, longitude: 43.9935),
    CityLocation(name: 'الرس', country: 'السعودية', region: CityRegion.saudi, latitude: 25.8694, longitude: 43.4973),
    CityLocation(name: 'البكيرية', country: 'السعودية', region: CityRegion.saudi, latitude: 26.1444, longitude: 43.6589),
    CityLocation(name: 'المذنب', country: 'السعودية', region: CityRegion.saudi, latitude: 25.8601, longitude: 44.2223),
    CityLocation(name: 'الخرج', country: 'السعودية', region: CityRegion.saudi, latitude: 24.1556, longitude: 47.3118),
    CityLocation(name: 'المجمعة', country: 'السعودية', region: CityRegion.saudi, latitude: 25.9039, longitude: 45.3456),
    CityLocation(name: 'الزلفي', country: 'السعودية', region: CityRegion.saudi, latitude: 26.2994, longitude: 44.8154),
    CityLocation(name: 'الدوادمي', country: 'السعودية', region: CityRegion.saudi, latitude: 24.5071, longitude: 44.3924),
    CityLocation(name: 'شقراء', country: 'السعودية', region: CityRegion.saudi, latitude: 25.2476, longitude: 45.2525),
    CityLocation(name: 'وادي الدواسر', country: 'السعودية', region: CityRegion.saudi, latitude: 20.4637, longitude: 44.7870),
    CityLocation(name: 'الأفلاج (ليلى)', country: 'السعودية', region: CityRegion.saudi, latitude: 22.2923, longitude: 46.7324),
    CityLocation(name: 'القويعية', country: 'السعودية', region: CityRegion.saudi, latitude: 24.0619, longitude: 45.2656),
    CityLocation(name: 'عفيف', country: 'السعودية', region: CityRegion.saudi, latitude: 23.9065, longitude: 42.9172),
    CityLocation(name: 'أبها', country: 'السعودية', region: CityRegion.saudi, latitude: 18.2164, longitude: 42.5053),
    CityLocation(name: 'خميس مشيط', country: 'السعودية', region: CityRegion.saudi, latitude: 18.3060, longitude: 42.7294),
    CityLocation(name: 'بيشة', country: 'السعودية', region: CityRegion.saudi, latitude: 20.0005, longitude: 42.6052),
    CityLocation(name: 'محايل عسير', country: 'السعودية', region: CityRegion.saudi, latitude: 18.5496, longitude: 42.0489),
    CityLocation(name: 'النماص', country: 'السعودية', region: CityRegion.saudi, latitude: 19.1200, longitude: 42.1300),
    CityLocation(name: 'الباحة', country: 'السعودية', region: CityRegion.saudi, latitude: 20.0129, longitude: 41.4677),
    CityLocation(name: 'بلجرشي', country: 'السعودية', region: CityRegion.saudi, latitude: 19.8594, longitude: 41.5572),
    CityLocation(name: 'جازان', country: 'السعودية', region: CityRegion.saudi, latitude: 16.8892, longitude: 42.5511),
    CityLocation(name: 'صبيا', country: 'السعودية', region: CityRegion.saudi, latitude: 17.1495, longitude: 42.6254),
    CityLocation(name: 'أبو عريش', country: 'السعودية', region: CityRegion.saudi, latitude: 16.9689, longitude: 42.8325),
    CityLocation(name: 'نجران', country: 'السعودية', region: CityRegion.saudi, latitude: 17.5656, longitude: 44.2289),
    CityLocation(name: 'شرورة', country: 'السعودية', region: CityRegion.saudi, latitude: 17.4850, longitude: 47.1100),
    CityLocation(name: 'حائل', country: 'السعودية', region: CityRegion.saudi, latitude: 27.5114, longitude: 41.7208),
    CityLocation(name: 'تبوك', country: 'السعودية', region: CityRegion.saudi, latitude: 28.3835, longitude: 36.5662),
    CityLocation(name: 'ضباء', country: 'السعودية', region: CityRegion.saudi, latitude: 27.3513, longitude: 35.6901),
    CityLocation(name: 'الوجه', country: 'السعودية', region: CityRegion.saudi, latitude: 26.2369, longitude: 36.4689),
    CityLocation(name: 'أملج', country: 'السعودية', region: CityRegion.saudi, latitude: 25.0213, longitude: 37.2685),
    CityLocation(name: 'سكاكا (الجوف)', country: 'السعودية', region: CityRegion.saudi, latitude: 29.9697, longitude: 40.2064),
    CityLocation(name: 'القريات', country: 'السعودية', region: CityRegion.saudi, latitude: 31.3318, longitude: 37.3428),
    CityLocation(name: 'دومة الجندل', country: 'السعودية', region: CityRegion.saudi, latitude: 29.8117, longitude: 39.8669),
    CityLocation(name: 'عرعر', country: 'السعودية', region: CityRegion.saudi, latitude: 30.9753, longitude: 41.0381),
    CityLocation(name: 'رفحاء', country: 'السعودية', region: CityRegion.saudi, latitude: 29.6200, longitude: 43.4931),
    CityLocation(name: 'طريف', country: 'السعودية', region: CityRegion.saudi, latitude: 31.6725, longitude: 38.6637),

    // ================= دول الخليج (20 مدينة) =================
    CityLocation(name: 'دبي', country: 'الإمارات', region: CityRegion.gulf, latitude: 25.2048, longitude: 55.2708),
    CityLocation(name: 'أبوظبي', country: 'الإمارات', region: CityRegion.gulf, latitude: 24.4539, longitude: 54.3773),
    CityLocation(name: 'الشارقة', country: 'الإمارات', region: CityRegion.gulf, latitude: 25.3463, longitude: 55.4209),
    CityLocation(name: 'العين', country: 'الإمارات', region: CityRegion.gulf, latitude: 24.1302, longitude: 55.8023),
    CityLocation(name: 'عجمان', country: 'الإمارات', region: CityRegion.gulf, latitude: 25.4052, longitude: 55.5136),
    CityLocation(name: 'رأس الخيمة', country: 'الإمارات', region: CityRegion.gulf, latitude: 25.7895, longitude: 55.9432),
    CityLocation(name: 'الفجيرة', country: 'الإمارات', region: CityRegion.gulf, latitude: 25.1288, longitude: 56.3265),
    CityLocation(name: 'الكويت', country: 'الكويت', region: CityRegion.gulf, latitude: 29.3759, longitude: 47.9774),
    CityLocation(name: 'الأحمدي', country: 'الكويت', region: CityRegion.gulf, latitude: 29.0769, longitude: 48.0839),
    CityLocation(name: 'الجهراء', country: 'الكويت', region: CityRegion.gulf, latitude: 29.3375, longitude: 47.6581),
    CityLocation(name: 'حولي', country: 'الكويت', region: CityRegion.gulf, latitude: 29.3328, longitude: 48.0286),
    CityLocation(name: 'الدوحة', country: 'قطر', region: CityRegion.gulf, latitude: 25.2854, longitude: 51.5310),
    CityLocation(name: 'الوكرة', country: 'قطر', region: CityRegion.gulf, latitude: 25.1659, longitude: 51.5976),
    CityLocation(name: 'الخور', country: 'قطر', region: CityRegion.gulf, latitude: 25.6804, longitude: 51.4969),
    CityLocation(name: 'المنامة', country: 'البحرين', region: CityRegion.gulf, latitude: 26.2285, longitude: 50.5860),
    CityLocation(name: 'المحرق', country: 'البحرين', region: CityRegion.gulf, latitude: 26.2572, longitude: 50.6119),
    CityLocation(name: 'الرفاع', country: 'البحرين', region: CityRegion.gulf, latitude: 26.1300, longitude: 50.5550),
    CityLocation(name: 'مسقط', country: 'عُمان', region: CityRegion.gulf, latitude: 23.5880, longitude: 58.3829),
    CityLocation(name: 'صلالة', country: 'عُمان', region: CityRegion.gulf, latitude: 17.0151, longitude: 54.0924),
    CityLocation(name: 'صحار', country: 'عُمان', region: CityRegion.gulf, latitude: 24.3461, longitude: 56.7075),
    CityLocation(name: 'نزوى', country: 'عُمان', region: CityRegion.gulf, latitude: 22.9333, longitude: 57.5333),

    // ================= العالم العربي (28 مدينة) =================
    CityLocation(name: 'القاهرة', country: 'مصر', region: CityRegion.arab, latitude: 30.0444, longitude: 31.2357),
    CityLocation(name: 'الإسكندرية', country: 'مصر', region: CityRegion.arab, latitude: 31.2001, longitude: 29.9187),
    CityLocation(name: 'الجيزة', country: 'مصر', region: CityRegion.arab, latitude: 30.0131, longitude: 31.2089),
    CityLocation(name: 'المنصورة', country: 'مصر', region: CityRegion.arab, latitude: 31.0409, longitude: 31.3785),
    CityLocation(name: 'أسوان', country: 'مصر', region: CityRegion.arab, latitude: 24.0889, longitude: 32.8998),
    CityLocation(name: 'شرم الشيخ', country: 'مصر', region: CityRegion.arab, latitude: 27.9158, longitude: 34.3300),
    CityLocation(name: 'عمّان', country: 'الأردن', region: CityRegion.arab, latitude: 31.9454, longitude: 35.9284),
    CityLocation(name: 'إربد', country: 'الأردن', region: CityRegion.arab, latitude: 32.5568, longitude: 35.8469),
    CityLocation(name: 'العقبة', country: 'الأردن', region: CityRegion.arab, latitude: 29.5321, longitude: 35.0063),
    CityLocation(name: 'القدس', country: 'فلسطين', region: CityRegion.arab, latitude: 31.7683, longitude: 35.2137),
    CityLocation(name: 'غزة', country: 'فلسطين', region: CityRegion.arab, latitude: 31.5017, longitude: 34.4668),
    CityLocation(name: 'رام الله', country: 'فلسطين', region: CityRegion.arab, latitude: 31.9038, longitude: 35.2034),
    CityLocation(name: 'بيروت', country: 'لبنان', region: CityRegion.arab, latitude: 33.8938, longitude: 35.5018),
    CityLocation(name: 'طرابلس', country: 'لبنان', region: CityRegion.arab, latitude: 34.4367, longitude: 35.8497),
    CityLocation(name: 'دمشق', country: 'سوريا', region: CityRegion.arab, latitude: 33.5138, longitude: 36.2765),
    CityLocation(name: 'حلب', country: 'سوريا', region: CityRegion.arab, latitude: 36.2021, longitude: 37.1343),
    CityLocation(name: 'بغداد', country: 'العراق', region: CityRegion.arab, latitude: 33.3152, longitude: 44.3661),
    CityLocation(name: 'البصرة', country: 'العراق', region: CityRegion.arab, latitude: 30.5085, longitude: 47.7804),
    CityLocation(name: 'الموصل', country: 'العراق', region: CityRegion.arab, latitude: 36.3489, longitude: 43.1577),
    CityLocation(name: 'أربيل', country: 'العراق', region: CityRegion.arab, latitude: 36.1911, longitude: 44.0092),
    CityLocation(name: 'صنعاء', country: 'اليمن', region: CityRegion.arab, latitude: 15.3694, longitude: 44.1910),
    CityLocation(name: 'عدن', country: 'اليمن', region: CityRegion.arab, latitude: 12.7855, longitude: 45.0187),
    CityLocation(name: 'الخرطوم', country: 'السودان', region: CityRegion.arab, latitude: 15.5007, longitude: 32.5599),
    CityLocation(name: 'طرابلس', country: 'ليبيا', region: CityRegion.arab, latitude: 32.8872, longitude: 13.1913),
    CityLocation(name: 'بنغازي', country: 'ليبيا', region: CityRegion.arab, latitude: 32.1194, longitude: 20.0868),
    CityLocation(name: 'تونس', country: 'تونس', region: CityRegion.arab, latitude: 36.8065, longitude: 10.1815),
    CityLocation(name: 'الجزائر', country: 'الجزائر', region: CityRegion.arab, latitude: 36.7538, longitude: 3.0588),
    CityLocation(name: 'وهران', country: 'الجزائر', region: CityRegion.arab, latitude: 35.6969, longitude: -0.6331),
    CityLocation(name: 'الرباط', country: 'المغرب', region: CityRegion.arab, latitude: 34.0209, longitude: -6.8416),
    CityLocation(name: 'الدار البيضاء', country: 'المغرب', region: CityRegion.arab, latitude: 33.5731, longitude: -7.5898),
    CityLocation(name: 'مراكش', country: 'المغرب', region: CityRegion.arab, latitude: 31.6295, longitude: -7.9811),
    CityLocation(name: 'نواكشوط', country: 'موريتانيا', region: CityRegion.arab, latitude: 18.0735, longitude: -15.9582),

    // ================= مدن عالمية (20 مدينة) =================
    CityLocation(name: 'إسطنبول', country: 'تركيا', region: CityRegion.world, latitude: 41.0082, longitude: 28.9784),
    CityLocation(name: 'أنقرة', country: 'تركيا', region: CityRegion.world, latitude: 39.9334, longitude: 32.8597),
    CityLocation(name: 'طرابزون', country: 'تركيا', region: CityRegion.world, latitude: 41.0027, longitude: 39.7168),
    CityLocation(name: 'كوالالمبور', country: 'ماليزيا', region: CityRegion.world, latitude: 3.1390, longitude: 101.6869),
    CityLocation(name: 'جاكرتا', country: 'إندونيسيا', region: CityRegion.world, latitude: -6.2088, longitude: 106.8456),
    CityLocation(name: 'إسلام آباد', country: 'باكستان', region: CityRegion.world, latitude: 33.6844, longitude: 73.0479),
    CityLocation(name: 'كراتشي', country: 'باكستان', region: CityRegion.world, latitude: 24.8607, longitude: 67.0011),
    CityLocation(name: 'لندن', country: 'بريطانيا', region: CityRegion.world, latitude: 51.5074, longitude: -0.1278),
    CityLocation(name: 'مانشستر', country: 'بريطانيا', region: CityRegion.world, latitude: 53.4808, longitude: -2.2426),
    CityLocation(name: 'باريس', country: 'فرنسا', region: CityRegion.world, latitude: 48.8566, longitude: 2.3522),
    CityLocation(name: 'برلين', country: 'ألمانيا', region: CityRegion.world, latitude: 52.5200, longitude: 13.4050),
    CityLocation(name: 'ميونخ', country: 'ألمانيا', region: CityRegion.world, latitude: 48.1351, longitude: 11.5820),
    CityLocation(name: 'مدريد', country: 'إسبانيا', region: CityRegion.world, latitude: 40.4168, longitude: -3.7038),
    CityLocation(name: 'روما', country: 'إيطاليا', region: CityRegion.world, latitude: 41.9028, longitude: 12.4964),
    CityLocation(name: 'فيينا', country: 'النمسا', region: CityRegion.world, latitude: 48.2082, longitude: 16.3738),
    CityLocation(name: 'نيويورك', country: 'أمريكا', region: CityRegion.world, latitude: 40.7128, longitude: -74.0060),
    CityLocation(name: 'لوس أنجلوس', country: 'أمريكا', region: CityRegion.world, latitude: 34.0522, longitude: -118.2437),
    CityLocation(name: 'واشنطن', country: 'أمريكا', region: CityRegion.world, latitude: 38.9072, longitude: -77.0369),
    CityLocation(name: 'تورونتو', country: 'كندا', region: CityRegion.world, latitude: 43.6532, longitude: -79.3832),
    CityLocation(name: 'سيدني', country: 'أستراليا', region: CityRegion.world, latitude: -33.8688, longitude: 151.2093),
    CityLocation(name: 'طوكيو', country: 'اليابان', region: CityRegion.world, latitude: 35.6762, longitude: 139.6503),
  ];
}
