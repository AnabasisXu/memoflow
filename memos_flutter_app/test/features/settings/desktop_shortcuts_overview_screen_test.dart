import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memos_flutter_app/core/desktop/shortcuts.dart';
import 'package:memos_flutter_app/features/settings/desktop_shortcuts_overview_screen.dart';
import 'package:memos_flutter_app/i18n/strings.g.dart';

void main() {
  setUp(() => LocaleSettings.setLocale(AppLocale.en));

  testWidgets('filters shortcut rows by action label and binding', (
    tester,
  ) async {
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocaleUtils.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: DesktopShortcutsOverviewScreen(
            bindings: normalizeDesktopShortcutBindings(null),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Publish memo'), findsOneWidget);
    expect(find.text('Redo'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Publish');
    await tester.pump();

    expect(find.text('Publish memo'), findsOneWidget);
    expect(find.text('Redo'), findsNothing);

    await tester.enterText(find.byType(TextField), 'Esc');
    await tester.pump();

    expect(find.text('Back'), findsOneWidget);
    expect(find.text('Publish memo'), findsNothing);

    await tester.enterText(find.byType(TextField), 'no-such-shortcut');
    await tester.pump();

    expect(find.text('Back'), findsNothing);
    expect(find.text('Publish memo'), findsNothing);
  });
}
