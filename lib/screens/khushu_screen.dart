import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/prayer_models.dart';
import '../services/prayer_calculator.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/islamic_pattern_painter.dart';

/// Distraction-free Pre-Adhan Khushu' & Prayer Readiness Sanctuary Screen.
class KhushuReadinessScreen extends StatefulWidget {
  const KhushuReadinessScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  static Future<void> open(BuildContext context, AppController controller) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => KhushuReadinessScreen(controller: controller),
      ),
    );
  }

  @override
  State<KhushuReadinessScreen> createState() => _KhushuReadinessScreenState();
}

class _KhushuReadinessScreenState extends State<KhushuReadinessScreen> {
  final Set<int> _checkedSteps = {};

  static const _readinessSteps = [
    (
      title: 'إسباغ الوضوء والاستعداد قبل الأذان',
      subtitle: '«من توضأ فأحسن الوضوء خرجت خطاياه من جسده»',
    ),
    (
      title: 'ترديد الأذان خلف المؤذن',
      subtitle: 'قول مثل ما يقول المؤذن، وفي الحيعلتين: لا حول ولا قوة إلا بالله',
    ),
    (
      title: 'الصلاة على النبي ﷺ والدعاء بعد الأذان',
      subtitle: 'الدعاء بالوسيلة والفضيلة للنبي ﷺ',
    ),
    (
      title: 'الدعاء بين الأذان والإقامة',
      subtitle: '«الدعاء لا يُرد بين الأذان والإقامة» — وقت إجابة عظيم',
    ),
    (
      title: 'أداء السنة القبلية وإحضار القلب للخشوع',
      subtitle: 'تفريغ الذهن من شواغل الدنيا وتفعيل الوضع الصامت للجوال',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final next = widget.controller.nextPrayer;

        return Scaffold(
          backgroundColor: const Color(0xFF071A17),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            title: const Text(
              'وضع الخشوع والاستعداد للصلاة',
              style: TextStyle(color: Colors.white),
            ),
          ),
          body: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: IslamicPatternPainter(
                    color: Colors.white.withValues(alpha: 0.045),
                    spacing: 62,
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  children: [
                    // Serene Countdown Header
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 24,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(26),
                        color: Colors.white.withValues(alpha: 0.06),
                        border: Border.all(
                          color: AppColors.darkGold.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'الاستعداد لصلاة ${next.prayer.arabicName}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.darkGold,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              PrayerCalculator.formatCountdown(next.remaining),
                              style: theme.textTheme.displayMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2.5,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'موعد الأذان: ${PrayerCalculator.formatTime12hArabic(next.time)} • ${widget.controller.location.name}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ValueListenableBuilder<bool>(
                            valueListenable: widget.controller.isPlayingAdhan,
                            builder: (context, isPlaying, _) {
                              return FilledButton.icon(
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  widget.controller.toggleAdhanPlayback();
                                },
                                icon: Icon(
                                  isPlaying
                                      ? Icons.stop_rounded
                                      : Icons.volume_up_rounded,
                                ),
                                label: Text(
                                  isPlaying
                                      ? 'إيقاف صوت الأذان'
                                      : 'الاستماع لأذان الحرم المكي',
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.darkGold,
                                  foregroundColor: const Color(0xFF1A1205),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 12,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Authentic Dua after Adhan
                    Text(
                      'دعاء ما بعد الأذان',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.darkGold,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: Colors.white.withValues(alpha: 0.06),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                      child: const Text(
                        '«اللَّهُمَّ رَبَّ هَذِهِ الدَّعْوَةِ التَّامَّةِ، وَالصَّلَاةِ الْقَائِمَةِ، آتِ مُحَمَّدًا الْوَسِيلَةَ وَالْفَضِيلَةَ، وَابْعَثْهُ مَقَامًا مَحْمُودًا الَّذِي وَعَدْتَهُ».',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.5,
                          height: 1.9,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Interactive Pre-Prayer Sunnah Checklist
                    Text(
                      'سنن الاستعداد قبل الصلاة',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.darkGold,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ..._readinessSteps.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final step = entry.value;
                      final checked = _checkedSteps.contains(idx);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              if (checked) {
                                _checkedSteps.remove(idx);
                              } else {
                                _checkedSteps.add(idx);
                              }
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              color: checked
                                  ? AppColors.darkPrimary.withValues(alpha: 0.18)
                                  : Colors.white.withValues(alpha: 0.05),
                              border: Border.all(
                                color: checked
                                    ? AppColors.darkPrimary
                                    : Colors.white.withValues(alpha: 0.12),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  checked
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  color: checked
                                      ? AppColors.darkPrimary
                                      : Colors.white54,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        step.title,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          decoration: checked
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        step.subtitle,
                                        style: TextStyle(
                                          color: Colors.white
                                              .withValues(alpha: 0.68),
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
