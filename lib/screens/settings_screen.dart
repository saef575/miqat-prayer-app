import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models/prayer_models.dart';
import '../state/app_controller.dart';
import '../widgets/city_picker_sheet.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _SectionHeader(title: 'الموقع والمدينة'),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.location_on_rounded, color: colors.primary),
                title: const Text(
                  'المدينة الحالية',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(controller.location.displayLabel),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => CityPickerSheet.show(context, controller),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.my_location_rounded, color: colors.secondary),
                title: const Text(
                  'تحديث الموقع عبر GPS',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('تحديد إحداثياتك تلقائياً لمواقيت أدق'),
                trailing: controller.isDetectingLocation
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh_rounded),
                onTap: controller.isDetectingLocation
                    ? null
                    : () async {
                        final err = await controller.detectGpsLocation();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              err ??
                                  'تم تحديث موقعك إلى: ${controller.location.displayLabel}',
                            ),
                          ),
                        );
                      },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        _SectionHeader(title: 'التنبيهات والإشعارات'),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              SwitchListTile(
                secondary: Icon(
                  Icons.notifications_active_rounded,
                  color: colors.primary,
                ),
                title: const Text(
                  'تنبيه عند دخول وقت الصلاة',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('إشعار عند حلول موعد الأذان لكل صلاة مفعّلة'),
                value: controller.adhanEnabled,
                onChanged: controller.setAdhanEnabled,
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: Icon(
                  Icons.volume_up_rounded,
                  color: colors.primary,
                ),
                title: const Text(
                  'صوت الأذان (الحرم المكي)',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('تشغيل صوت الأذان ونغمة التذكير داخل التطبيق'),
                value: controller.adhanSoundEnabled,
                onChanged: controller.setAdhanSoundEnabled,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: ValueListenableBuilder<bool>(
                  valueListenable: controller.isPlayingAdhan,
                  builder: (context, isPlaying, _) {
                    return Row(
                      children: [
                        Expanded(
                          child: FilledButton.tonalIcon(
                            onPressed: () => controller.toggleAdhanPlayback(),
                            icon: Icon(
                              isPlaying
                                  ? Icons.stop_rounded
                                  : Icons.play_arrow_rounded,
                            ),
                            label: Text(
                              isPlaying
                                  ? 'إيقاف الأذان'
                                  : 'استماع لأذان مكة',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () => controller.playPreAdhanChime(),
                          icon: const Icon(Icons.notifications_outlined, size: 18),
                          label: const Text('نغمة 5 د'),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: Icon(
                  Icons.alarm_rounded,
                  color: colors.secondary,
                ),
                title: Text(
                  'تنبيه قبل الأذان بـ ${controller.preAdhanMinutes} دقائق',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text('تذكير مبكر للاستعداد والوضوء قبل الأذان'),
                value: controller.preAdhanEnabled,
                onChanged: controller.setPreAdhanEnabled,
              ),
              if (controller.preAdhanEnabled) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Row(
                    children: [
                      const Text(
                        'وقت التذكير:',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          children: [5, 10, 15].map((mins) {
                            final selected = controller.preAdhanMinutes == mins;
                            return ChoiceChip(
                              label: Text('$mins دقائق'),
                              selected: selected,
                              onSelected: (_) =>
                                  controller.setPreAdhanMinutes(mins),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.send_rounded, color: colors.primary),
                title: const Text(
                  'تجربة الإشعار الآن',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  kIsWeb
                      ? 'تعمل الإشعارات المحلية على الآيفون والأندرويد'
                      : 'إشعارات مجدولة حالياً: ${controller.scheduledNotificationsCount}',
                ),
                onTap: () async {
                  final sent = await controller.sendTestNotification();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        sent
                            ? 'تم إرسال إشعار تجريبي!'
                            : 'معاينة الويب لا تدعم إشعارات iOS المحلية — ستعمل تلقائياً على الآيفون.',
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        _SectionHeader(title: 'طريقة الحساب والتقويم'),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.calculate_rounded, color: colors.primary),
                title: const Text(
                  'طريقة حساب المواقيت',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(controller.method.arabicName),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => _showMethodPicker(context),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.balance_rounded, color: colors.secondary),
                title: const Text(
                  'المذهب الفقهي (وقت العصر)',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(controller.madhab.arabicName),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: () => _showMadhabPicker(context),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_month_rounded,
                          color: colors.primary,
                          size: 22,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'تعديل التاريخ الهجري',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                controller.hijriDate.formatted,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurface.withValues(alpha: 0.65),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: Wrap(
                        spacing: 8,
                        children: [-2, -1, 0, 1, 2].map((offset) {
                          final label = offset == 0
                              ? 'تلقائي'
                              : (offset > 0 ? '+$offset يوم' : '$offset يوم');
                          return ChoiceChip(
                            label: Text(label),
                            selected: controller.hijriOffset == offset,
                            onSelected: (_) => controller.setHijriOffset(offset),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        _SectionHeader(title: 'المظهر'),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto_rounded),
                  label: Text('تلقائي'),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_rounded),
                  label: Text('نهاري'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_rounded),
                  label: Text('ليلي'),
                ),
              ],
              selected: {controller.themeMode},
              onSelectionChanged: (modes) =>
                  controller.setThemeMode(modes.first),
            ),
          ),
        ),
        if (kIsWeb) ...[
          const SizedBox(height: 20),
          _SectionHeader(title: 'تثبيت التطبيق على الآيفون'),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.ios_share_rounded, color: colors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'لتثبيت ميقات على شاشة الآيفون الرئيسية: افتح الرابط في Safari ← اضغط زر المشاركة بالأسفل ← اختر "إضافة إلى الشاشة الرئيسية".',
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _showMethodPicker(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'اختر طريقة حساب المواقيت',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
            ),
            ...CalculationMethod.values.map((method) {
              final selected = controller.method == method;
              return ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                title: Text(
                  method.arabicName,
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
                trailing: selected
                    ? Icon(
                        Icons.check_circle_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: () async {
                  await controller.setCalculationMethod(method);
                  if (context.mounted) Navigator.of(context).pop();
                },
              );
            }),
          ],
        );
      },
    );
  }

  Future<void> _showMadhabPicker(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'المذهب الفقهي لحساب العصر',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
            ),
            ...AsrMadhab.values.map((madhab) {
              final selected = controller.madhab == madhab;
              return ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                title: Text(
                  madhab.arabicName,
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
                trailing: selected
                    ? Icon(
                        Icons.check_circle_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
                onTap: () async {
                  await controller.setMadhab(madhab);
                  if (context.mounted) Navigator.of(context).pop();
                },
              );
            }),
          ],
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}
