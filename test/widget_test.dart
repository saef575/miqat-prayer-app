import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:miqat_prayer_app/main.dart';
import 'package:miqat_prayer_app/state/app_controller.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('MiqatApp renders prayer times, tabs, and 5-minute reminder', (
    tester,
  ) async {
    final controller = AppController();
    await tester.pumpWidget(MiqatApp(controller: controller));
    await tester.pump();

    expect(find.text('ميقات'), findsOneWidget);
    expect(find.text('المواقيت'), findsOneWidget);
    expect(find.text('القبلة'), findsOneWidget);
    expect(find.text('الأذكار'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('الفجر'), findsOneWidget);

    // Scroll down to reveal Maghrib and Isha in the SliverList
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('المغرب'), findsOneWidget);
    expect(find.text('العشاء'), findsOneWidget);

    // Navigate to Settings tab and verify the 5-minute pre-adhan reminder option
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    expect(find.text('تنبيه قبل الأذان بـ 5 دقائق'), findsOneWidget);
  });
}
