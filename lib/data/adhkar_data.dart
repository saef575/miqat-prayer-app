enum DhikrCategory {
  morning,
  evening,
  afterPrayer,
  sleep,
}

extension DhikrCategoryInfo on DhikrCategory {
  String get arabicTitle {
    switch (this) {
      case DhikrCategory.morning:
        return 'أذكار الصباح';
      case DhikrCategory.evening:
        return 'أذكار المساء';
      case DhikrCategory.afterPrayer:
        return 'أذكار بعد الصلاة';
      case DhikrCategory.sleep:
        return 'أذكار النوم';
    }
  }
}

class DhikrItem {
  const DhikrItem({
    required this.id,
    required this.category,
    required this.text,
    required this.targetCount,
    required this.reference,
  });

  final String id;
  final DhikrCategory category;
  final String text;
  final int targetCount;
  final String reference;
}

class TasbihPreset {
  const TasbihPreset({
    required this.phrase,
    required this.subtitle,
    required this.recommendedTarget,
  });

  final String phrase;
  final String subtitle;
  final int recommendedTarget;
}

class AdhkarData {
  static const List<TasbihPreset> tasbihPresets = [
    TasbihPreset(
      phrase: 'سبحان الله',
      subtitle: 'تنزيه الله وتعظيمه',
      recommendedTarget: 33,
    ),
    TasbihPreset(
      phrase: 'الحمد لله',
      subtitle: 'تملأ الميزان',
      recommendedTarget: 33,
    ),
    TasbihPreset(
      phrase: 'الله أكبر',
      subtitle: 'تملأ ما بين السماء والأرض',
      recommendedTarget: 33,
    ),
    TasbihPreset(
      phrase: 'لا إله إلا الله وحده لا شريك له',
      subtitle: 'له الملك وله الحمد وهو على كل شيء قدير',
      recommendedTarget: 100,
    ),
    TasbihPreset(
      phrase: 'أستغفر الله العظيم وأتوب إليه',
      subtitle: 'الاستغفار والتوبة',
      recommendedTarget: 100,
    ),
    TasbihPreset(
      phrase: 'اللهم صلِّ وسلِّم على نبينا محمد',
      subtitle: 'الصلاة على النبي ﷺ',
      recommendedTarget: 100,
    ),
    TasbihPreset(
      phrase: 'سبحان الله وبحمده، سبحان الله العظيم',
      subtitle: 'كلمتان خفيفتان على اللسان ثقيلتان في الميزان',
      recommendedTarget: 100,
    ),
  ];

  static const List<DhikrItem> all = [
    // أذكار الصباح
    DhikrItem(
      id: 'm1',
      category: DhikrCategory.morning,
      text:
          'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَن ذَا الَّذِي يَشْفَعُ عِندَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِّنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ.',
      targetCount: 1,
      reference: 'آية الكرسي — من قرأها حين يصبح أُجير من الجن حتى يمسي',
    ),
    DhikrItem(
      id: 'm2',
      category: DhikrCategory.morning,
      text:
          'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذَا الْيَوْمِ وَشَرِّ مَا بَعْدَهُ.',
      targetCount: 1,
      reference: 'رواه مسلم',
    ),
    DhikrItem(
      id: 'm3',
      category: DhikrCategory.morning,
      text:
          'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.',
      targetCount: 1,
      reference: 'سيد الاستغفار — رواه البخاري',
    ),
    DhikrItem(
      id: 'm4',
      category: DhikrCategory.morning,
      text:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.',
      targetCount: 3,
      reference: 'رواه أبو داود والترمذي',
    ),
    DhikrItem(
      id: 'm5',
      category: DhikrCategory.morning,
      text:
          'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا.',
      targetCount: 3,
      reference: 'رواه أبو داود وأحمد',
    ),
    DhikrItem(
      id: 'm6',
      category: DhikrCategory.morning,
      text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.',
      targetCount: 100,
      reference: 'حُطّت خطاياه وإن كانت مثل زبد البحر — متفق عليه',
    ),

    // أذكار المساء
    DhikrItem(
      id: 'e1',
      category: DhikrCategory.evening,
      text:
          'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا.',
      targetCount: 1,
      reference: 'رواه مسلم',
    ),
    DhikrItem(
      id: 'e2',
      category: DhikrCategory.evening,
      text:
          'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ.',
      targetCount: 1,
      reference: 'رواه الترمذي',
    ),
    DhikrItem(
      id: 'e3',
      category: DhikrCategory.evening,
      text: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.',
      targetCount: 3,
      reference: 'رواه مسلم',
    ),
    DhikrItem(
      id: 'e4',
      category: DhikrCategory.evening,
      text:
          'اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ.',
      targetCount: 3,
      reference: 'رواه أبو داود',
    ),
    DhikrItem(
      id: 'e5',
      category: DhikrCategory.evening,
      text:
          'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ.',
      targetCount: 7,
      reference: 'كفاه الله ما أهمه من أمر الدنيا والآخرة',
    ),

    // أذكار بعد الصلاة
    DhikrItem(
      id: 'p1',
      category: DhikrCategory.afterPrayer,
      text:
          'أَسْتَغْفِرُ اللَّهَ (ثلاثاً)، اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ.',
      targetCount: 1,
      reference: 'رواه مسلم',
    ),
    DhikrItem(
      id: 'p2',
      category: DhikrCategory.afterPrayer,
      text:
          'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، اللَّهُمَّ لَا مَانِعَ لِمَا أَعْطَيْتَ، وَلَا مُعْطِيَ لِمَا مَنَعْتَ، وَلَا يَنْفَعُ ذَا الْجَدِّ مِنْكَ الْجَدُّ.',
      targetCount: 1,
      reference: 'متفق عليه',
    ),
    DhikrItem(
      id: 'p3',
      category: DhikrCategory.afterPrayer,
      text: 'سُبْحَانَ اللَّهِ.',
      targetCount: 33,
      reference: 'دبر كل صلاة مكتوبة — رواه مسلم',
    ),
    DhikrItem(
      id: 'p4',
      category: DhikrCategory.afterPrayer,
      text: 'الْحَمْدُ لِلَّهِ.',
      targetCount: 33,
      reference: 'دبر كل صلاة مكتوبة — رواه مسلم',
    ),
    DhikrItem(
      id: 'p5',
      category: DhikrCategory.afterPrayer,
      text: 'اللَّهُ أَكْبَرُ.',
      targetCount: 33,
      reference: 'دبر كل صلاة مكتوبة — رواه مسلم',
    ),
    DhikrItem(
      id: 'p6',
      category: DhikrCategory.afterPrayer,
      text:
          'اللَّهُمَّ أَعِنِّي عَلَى ذِكْرِكَ، وَشُكْرِكَ، وَحُسْنِ عِبَادَتِكَ.',
      targetCount: 1,
      reference: 'رواه أبو داود والنسائي',
    ),

    // أذكار النوم
    DhikrItem(
      id: 's1',
      category: DhikrCategory.sleep,
      text: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا.',
      targetCount: 1,
      reference: 'رواه البخاري',
    ),
    DhikrItem(
      id: 's2',
      category: DhikrCategory.sleep,
      text:
          'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ.',
      targetCount: 3,
      reference: 'رواه أبو داود والترمذي',
    ),
    DhikrItem(
      id: 's3',
      category: DhikrCategory.sleep,
      text:
          'بِاسْمِكَ رَبِّي وَضَعْتُ جَنْبِي، وَبِكَ أَرْفَعُهُ، فَإِنْ أَمْسَكْتَ نَفْسِي فَارْحَمْهَا، وَإِنْ أَرْسَلْتَهَا فَاحْفَظْهَا بِمَا تَحْفَظُ بِهِ عِبَادَكَ الصَّالِحِينَ.',
      targetCount: 1,
      reference: 'متفق عليه',
    ),
    DhikrItem(
      id: 's4',
      category: DhikrCategory.sleep,
      text:
          'سُبْحَانَ اللَّهِ (33)، وَالْحَمْدُ لِلَّهِ (33)، وَاللَّهُ أَكْبَرُ (34).',
      targetCount: 1,
      reference: 'تسبيح فاطمة رضي الله عنها — متفق عليه',
    ),
  ];

  static List<DhikrItem> byCategory(DhikrCategory category) =>
      all.where((item) => item.category == category).toList();
}
