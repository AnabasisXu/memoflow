import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memos_flutter_app/core/desktop/back_shortcut_listener.dart';
import 'package:memos_flutter_app/core/desktop/shortcuts.dart';

void main() {
  testWidgets('escape pops the current route', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      final navigatorKey = GlobalKey<NavigatorState>();
      final bindings = normalizeDesktopShortcutBindings(null);

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigatorKey,
          home: DesktopBackShortcutListener(
            navigatorKey: navigatorKey,
            bindings: bindings,
            child: const Scaffold(body: Text('home')),
          ),
        ),
      );
      navigatorKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('detail')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('detail'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.text('detail'), findsNothing);
      expect(find.text('home'), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('escape does not pop while editing text', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      final navigatorKey = GlobalKey<NavigatorState>();
      final bindings = normalizeDesktopShortcutBindings(null);

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigatorKey,
          home: DesktopBackShortcutListener(
            navigatorKey: navigatorKey,
            bindings: bindings,
            child: const Scaffold(body: Text('home')),
          ),
        ),
      );
      navigatorKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(
            body: TextField(key: ValueKey<String>('editor-field')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('editor-field')));
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
