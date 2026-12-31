import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'shortcuts.dart';

class DesktopBackShortcutListener extends StatefulWidget {
  const DesktopBackShortcutListener({
    super.key,
    required this.navigatorKey,
    required this.bindings,
    required this.child,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final Map<DesktopShortcutAction, DesktopShortcutBinding> bindings;
  final Widget child;

  @override
  State<DesktopBackShortcutListener> createState() =>
      _DesktopBackShortcutListenerState();
}

class _DesktopBackShortcutListenerState
    extends State<DesktopBackShortcutListener> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    if (!isKeyboardShortcutEnabled()) return false;
    final bindings = normalizeDesktopShortcutBindings(widget.bindings);
    if (!matchesDesktopShortcutAction(
      event: event,
      pressedKeys: HardwareKeyboard.instance.logicalKeysPressed,
      bindings: bindings,
      action: DesktopShortcutAction.back,
    )) {
      return false;
    }
    final focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext != null &&
        (focusContext.widget is EditableText ||
            focusContext.findAncestorWidgetOfExactType<EditableText>() !=
                null)) {
      return false;
    }
    final navigator = widget.navigatorKey.currentState;
    if (navigator == null || !navigator.canPop()) return false;
    unawaited(navigator.maybePop());
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
