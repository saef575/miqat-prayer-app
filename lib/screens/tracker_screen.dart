import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/prayer_models.dart';
import '../models/tracker_models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

class TrackerScreen extends StatelessWidget {
  const TrackerScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final completedFard = controller.todayCompletedFardCount;
    final rawatibRakahs = controller.todayRawatibRakahCount;
    final streak = controller.prayerStreakDays;
    final weeklyDays = controller.last7DaysSummary;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        // Top summary card: Streak + Fard + 12 Rawatib House in Paradise
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: isDark
                  ? const [Color(0xFF0E3932), Color(0xFF0A2024)]
                  : const [Color(0xFF0F5F50), Color(0xFF083930)],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _SummaryMetric(
                      icon: Icons.local_fire_department_rounded,
                      value: '$streak',
                      label: 'أيام المحافظة',
                      accent: AppColors.darkGold,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 44,
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                  Expanded(
                    child: _SummaryMetric(
                      icon: Icons.check_circle_outline_rounded,
                      value: '$completedFard / 5',
                      label: 'فرائض اليوم',
                      accent: Colors.white,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 44,
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                  Expanded(
                    child: _SummaryMetric(
                      icon: Icons.mosque_outlined,
                      value: '$rawatibRakahs / 12',
                      label: 'السنن الرواتب',
                      accent: AppColors.darkGold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: (rawatibRakahs / 12.0).clamp(0.0, 1.0),
                  minHeight: 7,
                  backgroundColor: Colors.white.withValues(alpha: 0.16),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.darkGold,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                rawatibRakahs >= 12
                    ? 'ما شاء الله! أتممت الـ 12 ركعة من السنن الرواتب اليوم.'
                    : '«من صلّى اثنتي عشرة ركعة في يوم وليلة بُني له بهن بيت في الجنة» — رواه مسلم',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // 7-day consistency heatmap
        Text(
          'خريطة المحافظة (آخر 7 أيام)',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: weeklyDays.map((day) {
                final ratio = day.completedFard / 5.0;
                final isFull = day.completedFard == 5;
                return Column(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isFull
                            ? colors.primary
                            : ratio > 0
                                ? colors.primary.withValues(
                                    alpha: 0.18 + ratio * 0.45,
                                  )
                                : colors.surfaceContainerHighest,
                        border: day.isToday
                            ? Border.all(color: colors.secondary, width: 2)
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: isFull
                          ? Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: colors.onPrimary,
                            )
                          : Text(
                              '${day.completedFard}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: ratio > 0.5
                                    ? Colors.white
                                    : colors.onSurface,
                              ),
                            ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      day.shortWeekday,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight:
                            day.isToday ? FontWeight.w800 : FontWeight.w500,
                        color: day.isToday
                            ? colors.primary
                            : colors.onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // 5 Obligatory Prayers section
        Row(
          children: [
            Text(
              'الصلوات الخمس اليوم',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            Text(
              'اضغط للتبديل (وقتها / جماعة)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurface.withValues(alpha: 0.55),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: PrayerType.values
                .where((p) => p.isObligatory)
                .toList()
                .asMap()
                .entries
                .map((entry) {
              final idx = entry.key;
              final prayer = entry.value;
              final status = controller.todayPrayerStatus(prayer);
              return Column(
                children: [
                  if (idx > 0) const Divider(height: 1),
                  ListTile(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      controller.cycleTodayPrayerStatus(prayer);
                    },
                    leading: CircleAvatar(
                      backgroundColor: status.isCompleted
                          ? colors.primary.withValues(alpha: 0.16)
                          : colors.surfaceContainerHighest,
                      child: Icon(
                        prayer.icon,
                        size: 20,
                        color: status.isCompleted
                            ? colors.primary
                            : colors.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                    title: Text(
                      'صلاة ${prayer.arabicName}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    trailing: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: status == PrayerLogStatus.congregation
                            ? colors.secondary.withValues(alpha: 0.2)
                            : status == PrayerLogStatus.onTime
                                ? colors.primary.withValues(alpha: 0.16)
                                : colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: status == PrayerLogStatus.congregation
                              ? colors.secondary
                              : status == PrayerLogStatus.onTime
                                  ? colors.primary
                                  : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            status == PrayerLogStatus.congregation
                                ? Icons.groups_rounded
                                : status == PrayerLogStatus.onTime
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                            size: 16,
                            color: status == PrayerLogStatus.congregation
                                ? colors.secondary
                                : status == PrayerLogStatus.onTime
                                    ? colors.primary
                                    : colors.onSurface.withValues(alpha: 0.45),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            status.arabicLabel,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 20),

        // 12 Sunnah Rawatib + Duha & Witr
        Text(
          'السنن الرواتب (12 ركعة) والنوافل',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: SunnahPrayer.values.asMap().entries.map((entry) {
              final idx = entry.key;
              final sunnah = entry.value;
              final done = controller.isTodaySunnahDone(sunnah);
              return Column(
                children: [
                  if (idx > 0) const Divider(height: 1),
                  CheckboxListTile(
                    value: done,
                    onChanged: (_) {
                      HapticFeedback.lightImpact();
                      controller.toggleTodaySunnah(sunnah);
                    },
                    title: Text(
                      sunnah.arabicName,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        decoration: done ? TextDecoration.lineThrough : null,
                        color: done
                            ? colors.onSurface.withValues(alpha: 0.55)
                            : colors.onSurface,
                      ),
                    ),
                    subtitle: Text(
                      sunnah.isRawatib
                          ? '${sunnah.rakahCount} ركعات • من السنن الرواتب'
                          : 'نافلة يومية مستحبة',
                    ),
                    secondary: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: (sunnah.isRawatib
                                ? colors.secondary
                                : colors.primary)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${sunnah.rakahCount} ر',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: sunnah.isRawatib
                              ? colors.secondary
                              : colors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'جميع بيانات المتابعة محفوظة محلياً على جهازك بخصوصية كاملة دون رفعها لأي خادم.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurface.withValues(alpha: 0.55),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.icon,
    required this.value,
    required this.label,
    required this.accent,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: accent, size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            color: accent,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.78),
            fontSize: 11.5,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
