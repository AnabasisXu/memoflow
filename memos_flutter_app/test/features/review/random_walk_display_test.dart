import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memos_flutter_app/data/models/app_preferences.dart';
import 'package:memos_flutter_app/features/review/random_walk_display.dart';
import 'package:memos_flutter_app/i18n/strings.g.dart';

void main() {
  group('exactDaysAgo', () {
    test('returns 0 for the same local day', () {
      final target = DateTime(2024, 1, 2, 0, 1);
      final now = DateTime(2024, 1, 2, 23, 59);

      expect(exactDaysAgo(target, now), 0);
      expect(formatExactDaysAgo(0, AppLanguage.zhHans), '0天前');
    });

    test('returns 1 across a date boundary even when under 24 hours', () {
      final target = DateTime(2024, 1, 1, 23, 59);
      final now = DateTime(2024, 1, 2, 0, 1);

      expect(exactDaysAgo(target, now), 1);
    });
  });

  group('resolveDayPeriod', () {
    testWidgets('maps boundary times correctly', (tester) async {
      final cases = <MapEntry<DateTime, String>>[
        MapEntry(DateTime(2024, 1, 1, 4, 59), '夜晚'),
        MapEntry(DateTime(2024, 1, 1, 5, 0), '清晨'),
        MapEntry(DateTime(2024, 1, 1, 7, 59), '清晨'),
        MapEntry(DateTime(2024, 1, 1, 8, 0), '上午'),
        MapEntry(DateTime(2024, 1, 1, 10, 59), '上午'),
        MapEntry(DateTime(2024, 1, 1, 11, 0), '中午'),
        MapEntry(DateTime(2024, 1, 1, 12, 59), '中午'),
        MapEntry(DateTime(2024, 1, 1, 13, 0), '下午'),
        MapEntry(DateTime(2024, 1, 1, 16, 59), '下午'),
        MapEntry(DateTime(2024, 1, 1, 17, 0), '傍晚'),
        MapEntry(DateTime(2024, 1, 1, 18, 59), '傍晚'),
        MapEntry(DateTime(2024, 1, 1, 19, 0), '夜晚'),
      ];

      for (final entry in cases) {
        expect(
          await _resolvePeriod(tester, entry.key),
          entry.value,
          reason: entry.key.toIso8601String(),
        );
      }
    });
  });

}

Future<String> _resolvePeriod(WidgetTester tester, DateTime dateTime) async {
  LocaleSettings.setLocale(AppLocale.zhHans);
  late String result;

  await tester.pumpWidget(
    TranslationProvider(
      child: MaterialApp(
        home: Builder(
          builder: (context) {
            result = resolveDayPeriod(dateTime, context);
            return const SizedBox.shrink();
          },
        ),
      ),
    ),
  );

  return result;
}
