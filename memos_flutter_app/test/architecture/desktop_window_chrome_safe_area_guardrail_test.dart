import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memos_flutter_app/core/desktop/desktop_titlebar_navigation_policy.dart';

void main() {
  test('desktop window chrome safe-area seam stays lower-layer safe', () async {
    final helper = File('lib/core/desktop/window_chrome_safe_area.dart');
    expect(helper.existsSync(), isTrue);

    final contents = await helper.readAsString();
    const forbiddenImports = <String>[
      'package:memos_flutter_app/features/',
      'package:memos_flutter_app/state/',
      'package:memos_flutter_app/application/',
      'package:memos_flutter_app/data/',
      '../../features/',
      '../../state/',
      '../../application/',
      '../../data/',
      '../features/',
      '../state/',
      '../application/',
      '../data/',
    ];

    final violations = <String>[];
    for (final line in contents.split('\n')) {
      final trimmed = line.trim();
      if (!trimmed.startsWith('import ')) continue;
      final match = RegExp(
        r"""^import ['"]([^'"]+)['"];$""",
      ).firstMatch(trimmed);
      if (match == null) continue;
      final importPath = match.group(1)!;
      if (forbiddenImports.any(importPath.startsWith)) {
        violations.add(importPath);
      }
    }

    expect(
      violations,
      isEmpty,
      reason: violations.isEmpty
          ? null
          : 'window chrome safe-area seam must not import higher layers:\n'
                '${violations.join('\n')}',
    );
  });

  test('desktop secondary task surface seam stays lower-layer safe', () async {
    final helper = File(
      'lib/platform/widgets/platform_secondary_task_surface.dart',
    );
    expect(helper.existsSync(), isTrue);

    final contents = await helper.readAsString();
    const forbiddenImports = <String>[
      'package:memos_flutter_app/features/',
      'package:memos_flutter_app/state/',
      'package:memos_flutter_app/application/',
      'package:memos_flutter_app/data/',
      '../../features/',
      '../../state/',
      '../../application/',
      '../../data/',
      '../features/',
      '../state/',
      '../application/',
      '../data/',
    ];

    final violations = <String>[];
    for (final line in contents.split('\n')) {
      final trimmed = line.trim();
      if (!trimmed.startsWith('import ')) continue;
      final match = RegExp(
        r"""^import ['"]([^'"]+)['"];$""",
      ).firstMatch(trimmed);
      if (match == null) continue;
      final importPath = match.group(1)!;
      if (forbiddenImports.any(importPath.startsWith)) {
        violations.add(importPath);
      }
    }

    expect(
      violations,
      isEmpty,
      reason: violations.isEmpty
          ? null
          : 'secondary task surface seam must not import higher layers:\n'
                '${violations.join('\n')}',
    );
    expect(
      contents.contains('kMacosTrafficLightReservedWidth'),
      isFalse,
      reason: 'task surfaces should use dialog geometry, not magic padding.',
    );
  });

  test('macOS shell and settings window reuse chrome safe-area seam', () async {
    final shell = await File(
      'lib/features/home/desktop/apple_macos_page_shell.dart',
    ).readAsString();
    final settingsWindow = await File(
      'lib/features/settings/desktop_settings_window_app.dart',
    ).readAsString();
    final memoTitleBar = await File(
      'lib/features/memos/widgets/memos_list_macos_desktop_title_bar.dart',
    ).readAsString();
    final platformPage = await File(
      'lib/platform/widgets/platform_page.dart',
    ).readAsString();
    final shareTaskWindow = await File(
      'lib/features/share/desktop_share_task_window_app.dart',
    ).readAsString();

    expect(shell.contains('window_chrome_safe_area.dart'), isTrue);
    expect(
      shell.contains('resolveDesktopWindowChromeInsets') &&
          shell.contains('resolveMacosTrafficLightCompensation'),
      isTrue,
    );
    expect(settingsWindow.contains('window_chrome_safe_area.dart'), isTrue);
    expect(settingsWindow.contains('resolveDesktopWindowChromeInsets'), isTrue);
    expect(memoTitleBar.contains('window_chrome_safe_area.dart'), isTrue);
    expect(
      memoTitleBar.contains(
        'const double kMemosListMacosTrafficLightSafeInset = 92',
      ),
      isFalse,
    );
    expect(platformPage.contains('window_chrome_safe_area.dart'), isTrue);
    expect(
      platformPage.contains('desktopWindowChromeSafeArea') &&
          platformPage.contains('resolveDesktopWindowChromeInsets'),
      isTrue,
    );
    expect(
      shareTaskWindow.contains('desktopWindowChromeSafeArea: true'),
      isTrue,
    );
    expect(
      shareTaskWindow.contains('kMacosTrafficLightReservedWidth'),
      isFalse,
    );
  });

  test('desktop secondary pages consume shared chrome safe-area seam', () async {
    final consumers = <String, String>{
      'sync queue screen': 'lib/features/sync/sync_queue_screen.dart',
      'notifications screen':
          'lib/features/notifications/notifications_screen.dart',
    };

    for (final entry in consumers.entries) {
      final source = await File(entry.value).readAsString();
      expect(
        source.contains('desktopWindowChromeSafeArea: true'),
        isTrue,
        reason:
            '${entry.key} should opt into the shared desktop chrome safe-area.',
      );
      expect(
        source.contains('kMacosTrafficLightReservedWidth'),
        isFalse,
        reason:
            '${entry.key} must not use page-local macOS traffic-light padding.',
      );
    }
  });

  test('draft box desktop navigation embeds in home utility area', () async {
    final source = await File(
      'lib/features/memos/draft_box_screen.dart',
    ).readAsString();
    final memosList = await File(
      'lib/features/memos/memos_list_screen.dart',
    ).readAsString();
    final destinationBuilder = await File(
      'lib/features/home/app_drawer_destination_builder.dart',
    ).readAsString();

    expect(
      source.contains('kMacosTrafficLightReservedWidth'),
      isFalse,
      reason: 'Draft Box must not hardcode macOS traffic-light padding.',
    );
    expect(
      source.contains('resolveDesktopWindowChromeInsets'),
      isFalse,
      reason:
          'Draft Box should not own desktop window-control geometry directly.',
    );
    expect(
      source.contains('HomeScreenPresentation.desktopEmbedded'),
      isTrue,
      reason:
          'Desktop navigation Draft Box should render as an embedded home utility.',
    );
    expect(
      source.contains('DesktopEmbeddedUtilitySurface'),
      isTrue,
      reason: 'Desktop embedded Draft Box should not create its own shell.',
    );
    expect(
      memosList.contains('DesktopHomeUtilityView.draftBox') &&
          memosList.contains('desktopPrimaryContentOverride'),
      isTrue,
      reason:
          'Home desktop utility routing should own the red-box primary content replacement.',
    );
    expect(
      destinationBuilder.contains('DesktopHomeUtilityView.draftBox'),
      isTrue,
      reason: 'Desktop drawer Draft Box should route through home utility.',
    );
  });

  test('desktop secondary routes keep app-level back controls visible', () {
    for (final platform in <TargetPlatform>[
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    ]) {
      expect(
        debugDesktopRouteDismissalControlPolicy(
          platform: platform,
          navigationContext: DesktopTitlebarNavigationContext.secondaryTask,
        ),
        'visible',
      );
    }
  });

  test('migrated settings task flows use shared task surface helpers', () async {
    final shortcutEditor = await File(
      'lib/features/settings/shortcut_editor_screen.dart',
    ).readAsString();
    expect(shortcutEditor.contains('openShortcutEditor'), isTrue);
    expect(shortcutEditor.contains('PlatformSecondaryTaskFrame'), isTrue);
    expect(shortcutEditor.contains('showPlatformSecondaryTaskSurface'), isTrue);
    expect(shortcutEditor.contains('kMacosTrafficLightReservedWidth'), isFalse);

    final migratedEntries =
        <String, ({String path, String helper, String direct})>{
          'shortcuts settings': (
            path: 'lib/features/settings/shortcuts_settings_screen.dart',
            helper: 'openShortcutEditor',
            direct: 'ShortcutEditorScreen(',
          ),
          'memos route delegate': (
            path: 'lib/features/memos/memos_list_route_delegate.dart',
            helper: 'openShortcutEditor',
            direct: 'ShortcutEditorScreen(',
          ),
        };

    for (final entry in migratedEntries.entries) {
      final source = await File(entry.value.path).readAsString();
      expect(
        source.contains(entry.value.helper),
        isTrue,
        reason: '${entry.key} should use the shared task presenter.',
      );
      expect(
        source.contains(entry.value.direct),
        isFalse,
        reason:
            '${entry.key} must not directly push the task page as a page-local AppBar flow.',
      );
    }

    final lowerLayerViolations = <String>[];
    for (final root in <String>['lib/state', 'lib/application', 'lib/core']) {
      final directory = Directory(root);
      if (!directory.existsSync()) continue;
      for (final entity in directory.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final source = await entity.readAsString();
        if (source.contains('features/settings/shortcut_editor_screen.dart') ||
            source.contains('openShortcutEditor(')) {
          lowerLayerViolations.add(entity.path);
        }
      }
    }

    expect(
      lowerLayerViolations,
      isEmpty,
      reason: lowerLayerViolations.isEmpty
          ? null
          : 'state/application/core must not import settings task presenters:\n'
                '${lowerLayerViolations.join('\n')}',
    );
  });

  test('desktop settings app-owned close stays platform gated', () async {
    final settingsWindow = await File(
      'lib/features/settings/desktop_settings_window_app.dart',
    ).readAsString();

    expect(settingsWindow.contains('showAppCloseButton'), isTrue);
    expect(settingsWindow.contains('TargetPlatform.macOS'), isTrue);
    expect(settingsWindow.contains('if (showAppCloseButton)'), isTrue);
  });
}
