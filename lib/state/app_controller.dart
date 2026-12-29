import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/adhkar_data.dart';
import '../models/prayer_models.dart';
import '../services/adhan_audio_service.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../services/prayer_calculator.dart';

class AppController extends ChangeNotifier {
  AppController() {
    _recalculate();
  }

  static const _kCityName = 'city_name';
  static const _kCityCountry = 'city_country';
  static const _kCityLat = 'city_lat';
  static const _kCityLng = 'city_lng';
  static const _kCityIsGps = 'city_is_gps';
  static const _kMethod = 'calc_method';
  static const _kMadhab = 'asr_madhab';
  static const _kThemeMode = 'theme_mode';
  static const _kHijriOffset = 'hijri_offset';
  static const _kAdhanEnabled = 'adhan_enabled';
  static const _kAdhanSoundEnabled = 'adhan_sound_enabled';
  static const _kPreAdhanEnabled = 'pre_adhan_enabled';
  static const _kPreAdhanMinutes = 'pre_adhan_minutes';
  static const _kTasbihIndex = 'tasbih_index';
  static const _kTasbihCount = 'tasbih_count';
  static const _kTasbihTarget = 'tasbih_target';
  static const _kTasbihTotal = 'tasbih_total';

  SharedPreferences? _prefs;
  Timer? _clockTimer;

  CityLocation _location = PresetCities.defaultCity;
  CalculationMethod _method = CalculationMethod.ummAlQura;
  AsrMadhab _madhab = AsrMadhab.standard;
  ThemeMode _themeMode = ThemeMode.system;
  int _hijriOffset = 0;

  bool _adhanEnabled = true;
  bool _adhanSoundEnabled = true;
  bool _preAdhanEnabled = true;
  int _preAdhanMinutes = 5;
  String? _activeAlertBanner;
  String? _lastTriggeredAdhanKey;
  String? _lastTriggeredPreAdhanKey;
  final Map<PrayerType, bool> _prayerAlerts = {
    PrayerType.fajr: true,
    PrayerType.sunrise: false,
    PrayerType.dhuhr: true,
    PrayerType.asr: true,
    PrayerType.maghrib: true,
    PrayerType.isha: true,
  };

  bool _isDetectingLocation = false;
  int _scheduledNotificationsCount = 0;

  int _tasbihPresetIndex = 0;
  int _tasbihCount = 0;
  int _tasbihTarget = 33;
  int _tasbihLifetimeTotal = 0;

  final Map<String, int> _adhkarProgress = {};

  DateTime _now = DateTime.now();
  late DailyPrayerTimes _todayTimes;
  late DailyPrayerTimes _tomorrowTimes;
  late NextPrayerInfo _nextPrayer;
  late HijriDate _hijriDate;

  // --- Getters ---
  CityLocation get location => _location;
  CalculationMethod get method => _method;
  AsrMadhab get madhab => _madhab;
  ThemeMode get themeMode => _themeMode;
  int get hijriOffset => _hijriOffset;
  bool get adhanEnabled => _adhanEnabled;
  bool get adhanSoundEnabled => _adhanSoundEnabled;
  bool get preAdhanEnabled => _preAdhanEnabled;
  int get preAdhanMinutes => _preAdhanMinutes;
  String? get activeAlertBanner => _activeAlertBanner;
  ValueNotifier<bool> get isPlayingAdhan => AdhanAudioService.instance.isPlayingAdhan;
  bool get isDetectingLocation => _isDetectingLocation;
  int get scheduledNotificationsCount => _scheduledNotificationsCount;

  DateTime get now => _now;
  DailyPrayerTimes get todayTimes => _todayTimes;
  DailyPrayerTimes get tomorrowTimes => _tomorrowTimes;
  NextPrayerInfo get nextPrayer => _nextPrayer;
  HijriDate get hijriDate => _hijriDate;

  double get qiblaBearing => PrayerCalculator.qiblaBearing(
        latitude: _location.latitude,
        longitude: _location.longitude,
      );

  double get distanceToKaabaKm => PrayerCalculator.distanceToKaabaKm(
        latitude: _location.latitude,
        longitude: _location.longitude,
      );

  bool isPrayerAlertEnabled(PrayerType type) =>
      _prayerAlerts[type] ?? type.isObligatory;

  int get tasbihPresetIndex => _tasbihPresetIndex;
  TasbihPreset get activeTasbihPreset =>
      AdhkarData.tasbihPresets[_tasbihPresetIndex];
  int get tasbihCount => _tasbihCount;
  int get tasbihTarget => _tasbihTarget;
  int get tasbihLifetimeTotal => _tasbihLifetimeTotal;

  int dhikrDoneCount(String id) => _adhkarProgress[id] ?? 0;

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    _loadPreferences();
    _recalculate();
    notifyListeners();

    await NotificationService.instance.initialize();
    await _rescheduleNotifications();

    _clockTimer?.cancel();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final previousDay = _now.day;
      _now = DateTime.now();
      if (_now.day != previousDay) {
        _recalculate();
        _rescheduleNotifications();
      } else {
        _nextPrayer = PrayerCalculator.nextPrayer(
          now: _now,
          today: _todayTimes,
          tomorrow: _tomorrowTimes,
        );
      }
      _checkLiveAudioTriggers();
      notifyListeners();
    });
  }

  void _checkLiveAudioTriggers() {
    for (final entry in _todayTimes.entries) {
      final prayer = entry.key;
      final prayerTime = entry.value;
      if (!prayer.isObligatory || !isPrayerAlertEnabled(prayer)) continue;

      final dayKey = '${_now.year}-${_now.month}-${_now.day}_${prayer.name}';

      // 1) Pre-adhan reminder chime (e.g. 5 minutes before)
      if (_preAdhanEnabled && _preAdhanMinutes > 0) {
        final preTime = prayerTime.subtract(Duration(minutes: _preAdhanMinutes));
        final preDiff = _now.difference(preTime).inSeconds;
        if (preDiff >= 0 && preDiff <= 25 && _lastTriggeredPreAdhanKey != dayKey) {
          _lastTriggeredPreAdhanKey = dayKey;
          _activeAlertBanner =
              'اقترب وقت صلاة ${prayer.arabicName} — متبقي $_preAdhanMinutes دقائق على الأذان';
          if (_adhanSoundEnabled) {
            AdhanAudioService.instance.playPreAdhanChime();
          }
        }
      }

      // 2) At-Adhan Makkah audio
      final adhanDiff = _now.difference(prayerTime).inSeconds;
      if (_adhanEnabled &&
          adhanDiff >= 0 &&
          adhanDiff <= 25 &&
          _lastTriggeredAdhanKey != dayKey) {
        _lastTriggeredAdhanKey = dayKey;
        _activeAlertBanner = 'حان الآن موعد أذان ${prayer.arabicName}';
        if (_adhanSoundEnabled) {
          AdhanAudioService.instance.playAdhan();
        }
      }
    }
  }

  void _loadPreferences() {
    final p = _prefs;
    if (p == null) return;

    final savedName = p.getString(_kCityName);
    final savedLat = p.getDouble(_kCityLat);
    final savedLng = p.getDouble(_kCityLng);
    if (savedName != null && savedLat != null && savedLng != null) {
      _location = CityLocation(
        name: savedName,
        country: p.getString(_kCityCountry) ?? '',
        latitude: savedLat,
        longitude: savedLng,
        isGps: p.getBool(_kCityIsGps) ?? false,
      );
    }

    final methodIdx = p.getInt(_kMethod);
    if (methodIdx != null &&
        methodIdx >= 0 &&
        methodIdx < CalculationMethod.values.length) {
      _method = CalculationMethod.values[methodIdx];
    }

    final madhabIdx = p.getInt(_kMadhab);
    if (madhabIdx != null &&
        madhabIdx >= 0 &&
        madhabIdx < AsrMadhab.values.length) {
      _madhab = AsrMadhab.values[madhabIdx];
    }

    final themeIdx = p.getInt(_kThemeMode);
    if (themeIdx != null &&
        themeIdx >= 0 &&
        themeIdx < ThemeMode.values.length) {
      _themeMode = ThemeMode.values[themeIdx];
    }

    _hijriOffset = (p.getInt(_kHijriOffset) ?? 0).clamp(-2, 2);
    _adhanEnabled = p.getBool(_kAdhanEnabled) ?? true;
    _adhanSoundEnabled = p.getBool(_kAdhanSoundEnabled) ?? true;
    _preAdhanEnabled = p.getBool(_kPreAdhanEnabled) ?? true;
    _preAdhanMinutes = p.getInt(_kPreAdhanMinutes) ?? 5;

    for (final prayer in PrayerType.values) {
      final saved = p.getBool('alert_${prayer.name}');
      if (saved != null) {
        _prayerAlerts[prayer] = saved;
      }
    }

    final savedTasbihIdx = p.getInt(_kTasbihIndex) ?? 0;
    if (savedTasbihIdx >= 0 &&
        savedTasbihIdx < AdhkarData.tasbihPresets.length) {
      _tasbihPresetIndex = savedTasbihIdx;
    }
    _tasbihCount = p.getInt(_kTasbihCount) ?? 0;
    _tasbihTarget = p.getInt(_kTasbihTarget) ?? 33;
    _tasbihLifetimeTotal = p.getInt(_kTasbihTotal) ?? 0;
  }

  void _recalculate() {
    _now = DateTime.now();
    _todayTimes = PrayerCalculator.calculate(
      date: _now,
      latitude: _location.latitude,
      longitude: _location.longitude,
      method: _method,
      madhab: _madhab,
    );
    _tomorrowTimes = PrayerCalculator.calculate(
      date: _now.add(const Duration(days: 1)),
      latitude: _location.latitude,
      longitude: _location.longitude,
      method: _method,
      madhab: _madhab,
    );
    _nextPrayer = PrayerCalculator.nextPrayer(
      now: _now,
      today: _todayTimes,
      tomorrow: _tomorrowTimes,
    );
    _hijriDate = PrayerCalculator.toHijri(_now, dayOffset: _hijriOffset);
  }

  Future<void> _rescheduleNotifications() async {
    _scheduledNotificationsCount =
        await NotificationService.instance.schedulePrayerNotifications(
      today: _todayTimes,
      tomorrow: _tomorrowTimes,
      location: _location,
      adhanEnabled: _adhanEnabled,
      preAdhanEnabled: _preAdhanEnabled,
      preAdhanMinutes: _preAdhanMinutes,
      prayerToggles: _prayerAlerts,
    );
    notifyListeners();
  }

  // --- Mutations ---

  Future<void> setCity(CityLocation city) async {
    _location = city;
    await _prefs?.setString(_kCityName, city.name);
    await _prefs?.setString(_kCityCountry, city.country);
    await _prefs?.setDouble(_kCityLat, city.latitude);
    await _prefs?.setDouble(_kCityLng, city.longitude);
    await _prefs?.setBool(_kCityIsGps, city.isGps);
    _recalculate();
    notifyListeners();
    await _rescheduleNotifications();
  }

  Future<String?> detectGpsLocation() async {
    _isDetectingLocation = true;
    notifyListeners();

    final result = await LocationService.detectCurrentLocation();
    _isDetectingLocation = false;

    if (result.isSuccess && result.location != null) {
      await setCity(result.location!);
      return null;
    }

    notifyListeners();
    return result.errorMessage;
  }

  Future<void> setCalculationMethod(CalculationMethod newMethod) async {
    _method = newMethod;
    await _prefs?.setInt(_kMethod, newMethod.index);
    _recalculate();
    notifyListeners();
    await _rescheduleNotifications();
  }

  Future<void> setMadhab(AsrMadhab newMadhab) async {
    _madhab = newMadhab;
    await _prefs?.setInt(_kMadhab, newMadhab.index);
    _recalculate();
    notifyListeners();
    await _rescheduleNotifications();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs?.setInt(_kThemeMode, mode.index);
    notifyListeners();
  }

  Future<void> setHijriOffset(int offset) async {
    _hijriOffset = offset.clamp(-2, 2);
    await _prefs?.setInt(_kHijriOffset, _hijriOffset);
    _hijriDate = PrayerCalculator.toHijri(_now, dayOffset: _hijriOffset);
    notifyListeners();
  }

  Future<void> setAdhanEnabled(bool enabled) async {
    _adhanEnabled = enabled;
    await _prefs?.setBool(_kAdhanEnabled, enabled);
    notifyListeners();
    await _rescheduleNotifications();
  }

  Future<void> setAdhanSoundEnabled(bool enabled) async {
    _adhanSoundEnabled = enabled;
    await _prefs?.setBool(_kAdhanSoundEnabled, enabled);
    if (!enabled) {
      await AdhanAudioService.instance.stop();
    }
    notifyListeners();
  }

  Future<bool> toggleAdhanPlayback() async {
    if (AdhanAudioService.instance.isPlayingAdhan.value) {
      await AdhanAudioService.instance.stop();
      return false;
    }
    return AdhanAudioService.instance.playAdhan();
  }

  Future<bool> playPreAdhanChime() {
    return AdhanAudioService.instance.playPreAdhanChime();
  }

  Future<void> stopAdhan() async {
    await AdhanAudioService.instance.stop();
  }

  void dismissAlertBanner() {
    _activeAlertBanner = null;
    notifyListeners();
  }

  Future<void> setPreAdhanEnabled(bool enabled) async {
    _preAdhanEnabled = enabled;
    await _prefs?.setBool(_kPreAdhanEnabled, enabled);
    notifyListeners();
    await _rescheduleNotifications();
  }

  Future<void> setPreAdhanMinutes(int minutes) async {
    _preAdhanMinutes = minutes;
    await _prefs?.setInt(_kPreAdhanMinutes, minutes);
    notifyListeners();
    await _rescheduleNotifications();
  }

  Future<void> togglePrayerAlert(PrayerType prayer) async {
    final current = isPrayerAlertEnabled(prayer);
    _prayerAlerts[prayer] = !current;
    await _prefs?.setBool('alert_${prayer.name}', !current);
    notifyListeners();
    await _rescheduleNotifications();
  }

  Future<bool> sendTestNotification() {
    return NotificationService.instance.sendTestNotification(
      preAdhanMinutes: _preAdhanMinutes,
    );
  }

  // --- Adhkar & Tasbih ---

  void incrementDhikr(DhikrItem item) {
    final current = _adhkarProgress[item.id] ?? 0;
    if (current < item.targetCount) {
      _adhkarProgress[item.id] = current + 1;
      notifyListeners();
    }
  }

  void resetAdhkarCategory(DhikrCategory category) {
    for (final item in AdhkarData.byCategory(category)) {
      _adhkarProgress.remove(item.id);
    }
    notifyListeners();
  }

  Future<void> selectTasbihPreset(int index) async {
    _tasbihPresetIndex = index;
    _tasbihCount = 0;
    _tasbihTarget = AdhkarData.tasbihPresets[index].recommendedTarget;
    await _prefs?.setInt(_kTasbihIndex, _tasbihPresetIndex);
    await _prefs?.setInt(_kTasbihCount, _tasbihCount);
    await _prefs?.setInt(_kTasbihTarget, _tasbihTarget);
    notifyListeners();
  }

  Future<void> setTasbihTarget(int target) async {
    _tasbihTarget = target;
    await _prefs?.setInt(_kTasbihTarget, target);
    notifyListeners();
  }

  Future<bool> incrementTasbih() async {
    _tasbihCount += 1;
    _tasbihLifetimeTotal += 1;
    final reachedGoal = _tasbihTarget > 0 && _tasbihCount == _tasbihTarget;
    await _prefs?.setInt(_kTasbihCount, _tasbihCount);
    await _prefs?.setInt(_kTasbihTotal, _tasbihLifetimeTotal);
    notifyListeners();
    return reachedGoal;
  }

  Future<void> resetTasbihCount() async {
    _tasbihCount = 0;
    await _prefs?.setInt(_kTasbihCount, 0);
    notifyListeners();
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }
}
