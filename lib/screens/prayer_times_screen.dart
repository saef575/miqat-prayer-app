import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/cities_data.dart';
import '../models/prayer_models.dart';
import '../screens/khushu_screen.dart';
import '../services/prayer_calculator.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/city_picker_sheet.dart';
import '../widgets/islamic_pattern_painter.dart';

class PrayerTimesScreen extends StatelessWidget {
  const PrayerTimesScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final next = controller.nextPrayer;
    final today = controller.todayTimes;
    final isPreAdhanWindow =
        controller.preAdhanEnabled &&
        next.prayer.isObligatory &&
        next.remaining.inMinutes < controller.preAdhanMinutes;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        if (controller.activeAlertBanner != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
              child: MaterialBanner(
                backgroundColor: colors.primary.withValues(alpha: 0.14),
                leading: Icon(
                  Icons.volume_up_rounded,
                  color: colors.primary,
                ),
                content: Text(
                  controller.activeAlertBanner!,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      controller.stopAdhan();
                      controller.dismissAlertBanner();
                    },
                    child: const Text('إغلاق'),
                  ),
                ],
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: _HeroPrayerCard(
              controller: controller,
              isDark: isDark,
              isPreAdhanWindow: isPreAdhanWindow,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Row(
              children: [
                Text(
                  'مواقيت اليوم',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.secondary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.notifications_active_outlined,
                        size: 14,
                        color: colors.secondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        controller.preAdhanEnabled
                            ? 'تنبيه قبل الأذان بـ ${controller.preAdhanMinutes} د'
                            : 'تنبيه قبل الأذان متوقف',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isDark
                              ? AppColors.darkGold
                              : AppColors.lightPrimaryDeep,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList.separated(
            itemCount: today.entries.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final entry = today.entries[index];
              final prayer = entry.key;
              final time = entry.value;
              final isNext = next.prayer == prayer &&
                  next.time.day == today.date.day;
              final isPassed = controller.now.isAfter(time);
              final isAlertOn = controller.isPrayerAlertEnabled(prayer);

              return _PrayerRowCard(
                prayer: prayer,
                time: time,
                isNext: isNext,
                isPassed: isPassed,
                isAlertOn: isAlertOn,
                preAdhanMinutes: controller.preAdhanEnabled
                    ? controller.preAdhanMinutes
                    : null,
                onToggleAlert: () async {
                  await HapticFeedback.selectionClick();
                  await controller.togglePrayerAlert(prayer);
                },
              );
            },
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: _NightSunnahCard(today: today),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            child: _PinnedCitiesBoard(controller: controller),
          ),
        ),
      ],
    );
  }
}

class _HeroPrayerCard extends StatelessWidget {
  const _HeroPrayerCard({
    required this.controller,
    required this.isDark,
    required this.isPreAdhanWindow,
  });

  final AppController controller;
  final bool isDark;
  final bool isPreAdhanWindow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final next = controller.nextPrayer;

    final gradientColors = isDark
        ? const [Color(0xFF0E3932), Color(0xFF0A2024)]
        : const [Color(0xFF0F5F50), Color(0xFF083930)];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: gradientColors,
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : AppColors.lightPrimary)
                .withValues(alpha: 0.24),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: IslamicPatternPainter(
                  color: Colors.white.withValues(alpha: 0.06),
                  spacing: 56,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top row: City selector + Adhan audio button + GPS button
                  Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: InkWell(
                            onTap: () =>
                                CityPickerSheet.show(context, controller),
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.18),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    controller.location.isGps
                                        ? Icons.gps_fixed_rounded
                                        : Icons.location_on_rounded,
                                    color: AppColors.darkGold,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      controller.location.displayLabel,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: Colors.white70,
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ValueListenableBuilder<bool>(
                        valueListenable: controller.isPlayingAdhan,
                        builder: (context, isPlaying, _) {
                          return InkWell(
                            onTap: () async {
                              await HapticFeedback.lightImpact();
                              await controller.toggleAdhanPlayback();
                            },
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isPlaying
                                    ? AppColors.darkGold.withValues(alpha: 0.28)
                                    : Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isPlaying
                                      ? AppColors.darkGold
                                      : Colors.white.withValues(alpha: 0.18),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isPlaying
                                        ? Icons.stop_rounded
                                        : Icons.volume_up_rounded,
                                    color: AppColors.darkGold,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isPlaying ? 'إيقاف' : 'أذان',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        tooltip: 'تحديث الموقع عبر GPS',
                        onPressed: controller.isDetectingLocation
                            ? null
                            : () async {
                                final err =
                                    await controller.detectGpsLocation();
                                if (err != null && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(err)),
                                  );
                                }
                              },
                        icon: controller.isDetectingLocation
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(
                                Icons.my_location_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Dates (Hijri + Gregorian)
                  Text(
                    controller.hijriDate.formatted,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.darkGold,
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    PrayerCalculator.formatGregorianArabic(controller.now),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.78),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 18),

                  // Next Prayer label & live countdown
                  Text(
                    isPreAdhanWindow
                        ? 'اقترب أذان ${next.prayer.arabicName}'
                        : 'الصلاة القادمة: ${next.prayer.arabicName}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      PrayerCalculator.formatCountdown(next.remaining),
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2.0,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'موعدها الساعة ${PrayerCalculator.formatTime12hArabic(next.time)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),

                  // Smooth progress bar until next prayer
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: next.progress,
                      minHeight: 7,
                      backgroundColor: Colors.white.withValues(alpha: 0.16),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.darkGold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () => KhushuReadinessScreen.open(context, controller),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.11),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.darkGold.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.self_improvement_rounded,
                            color: AppColors.darkGold,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'وضع الخشوع والاستعداد لصلاة ${next.prayer.arabicName}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrayerRowCard extends StatelessWidget {
  const _PrayerRowCard({
    required this.prayer,
    required this.time,
    required this.isNext,
    required this.isPassed,
    required this.isAlertOn,
    required this.preAdhanMinutes,
    required this.onToggleAlert,
  });

  final PrayerType prayer;
  final DateTime time;
  final bool isNext;
  final bool isPassed;
  final bool isAlertOn;
  final int? preAdhanMinutes;
  final VoidCallback onToggleAlert;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final bgColor = isNext
        ? colors.primary.withValues(alpha: 0.12)
        : colors.surface;
    final borderColor = isNext
        ? colors.primary
        : colors.outline.withValues(alpha: 0.7);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: borderColor,
          width: isNext ? 1.6 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: isNext
                  ? colors.primary
                  : colors.surfaceContainerHighest.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              prayer.icon,
              size: 22,
              color: isNext
                  ? colors.onPrimary
                  : isPassed
                      ? colors.onSurface.withValues(alpha: 0.45)
                      : colors.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      prayer.arabicName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: isNext ? FontWeight.w800 : FontWeight.w700,
                        color: isPassed && !isNext
                            ? colors.onSurface.withValues(alpha: 0.58)
                            : colors.onSurface,
                      ),
                    ),
                    if (isNext) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'القادمة',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (isAlertOn && preAdhanMinutes != null && prayer.isObligatory)
                  Text(
                    'تنبيه قبل الأذان بـ $preAdhanMinutes دقائق',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurface.withValues(alpha: 0.55),
                      fontSize: 11.5,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            PrayerCalculator.formatTime12hArabic(time),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: isNext
                  ? colors.primary
                  : isPassed
                      ? colors.onSurface.withValues(alpha: 0.52)
                      : colors.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            tooltip: isAlertOn ? 'إيقاف التنبيه' : 'تفعيل التنبيه',
            onPressed: onToggleAlert,
            icon: Icon(
              isAlertOn
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_off_outlined,
              size: 21,
              color: isAlertOn
                  ? colors.secondary
                  : colors.onSurface.withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }
}

class _NightSunnahCard extends StatelessWidget {
  const _NightSunnahCard({required this.today});

  final DailyPrayerTimes today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: _NightStat(
                icon: Icons.bedtime_outlined,
                label: 'منتصف الليل الشرعي',
                value: PrayerCalculator.formatTime12hArabic(today.midnight),
                color: colors.primary,
              ),
            ),
            Container(
              width: 1,
              height: 40,
              color: colors.outline,
            ),
            Expanded(
              child: _NightStat(
                icon: Icons.auto_awesome_outlined,
                label: 'الثلث الأخير من الليل',
                value: PrayerCalculator.formatTime12hArabic(
                  today.lastThirdOfNight,
                ),
                color: colors.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NightStat extends StatelessWidget {
  const _NightStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, size: 19, color: color),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _PinnedCitiesBoard extends StatelessWidget {
  const _PinnedCitiesBoard({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final pinned = controller.pinnedCities;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.public_rounded, size: 18, color: colors.primary),
            const SizedBox(width: 6),
            Text(
              'مقارنة المدن (العائلة والسفر)',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () => _showAddPinnedCityDialog(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('إضافة مدينة'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (pinned.isEmpty)
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                'أضف مدن عائلتك أو وجهات سفرك لمقارنة أوقات الصلاة بسهولة.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurface.withValues(alpha: 0.65),
                ),
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: pinned.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final city = pinned[index];
                final next = controller.nextPrayerForCity(city);
                return SizedBox(
                  width: 168,
                  child: Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  city.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () => controller.removePinnedCity(city),
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 16,
                                  color: colors.onSurface.withValues(alpha: 0.45),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            'القادمة: ${next.prayer.arabicName}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            PrayerCalculator.formatTime12hArabic(next.time),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Future<void> _showAddPinnedCityDialog(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          itemCount: CitiesData.all.length,
          itemBuilder: (context, index) {
            final city = CitiesData.all[index];
            final alreadyAdded =
                controller.pinnedCities.any((c) => c.name == city.name);
            return ListTile(
              title: Text(city.name),
              subtitle: Text(city.country),
              trailing: alreadyAdded
                  ? Icon(
                      Icons.check_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : const Icon(Icons.add_circle_outline_rounded),
              onTap: () async {
                await controller.addPinnedCity(city);
                if (context.mounted) Navigator.of(context).pop();
              },
            );
          },
        );
      },
    );
  }
}
