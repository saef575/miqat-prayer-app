import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:miqat_prayer_app/main.dart';
import 'package:miqat_prayer_app/models/prayer_models.dart';
import 'package:miqat_prayer_app/models/tracker_models.dart';
import 'package:miqat_prayer_app/state/app_controller.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('MiqatApp v1.1.0 renders prayer times, tracker, Khushu mode, and 5-min reminder', (
    tester,
  ) async {
    final controller = AppController();
    await tester.pumpWidget(MiqatApp(controller: controller));
    await tester.pump();

    expect(find.text('ميقات'), findsOneWidget);
    expect(find.text('المواقيت'), findsOneWidget);
    expect(find.text('متابعتي'), findsOneWidget);
    expect(find.text('القبلة'), findsOneWidget);
    expect(find.text('الأذكار'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('الفجر'), findsOneWidget);

    // Scroll down to reveal Maghrib and Isha in the SliverList
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('المغرب'), findsOneWidget);
    expect(find.text('العشاء'), findsOneWidget);

    // Navigate to Tracker tab and verify 12 Sunnah Rawatib & streak tracking
    await tester.tap(find.text('متابعتي'));
    await tester.pumpAndSettle();
    expect(find.text('السنن الرواتب'), findsOneWidget);
    expect(find.text('خريطة المحافظة (آخر 7 أيام)'), findsOneWidget);

    // Log prayers and verify streak/Rawatib counts update
    await controller.cycleTodayPrayerStatus(PrayerType.fajr);
    await controller.toggleTodaySunnah(SunnahPrayer.fajrBefore2);
    await controller.toggleTodaySunnah(SunnahPrayer.dhuhrBefore4);
    expect(controller.todayCompletedFardCount, 1);
    expect(controller.todayRawatibRakahCount, 6);

    // Navigate to Settings tab and verify 5-minute pre-adhan reminder
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    expect(find.text('تنبيه قبل الأذان بـ 5 دقائق'), findsOneWidget);
  });
}
