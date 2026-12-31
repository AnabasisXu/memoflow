import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memos_flutter_app/features/memos/memo_card_action.dart';
import 'package:memos_flutter_app/features/memos/widgets/memo_card_action_menu.dart';

void main() {
  testWidgets('arrow keys move focus and Enter selects the focused action', (
    tester,
  ) async {
    MemoCardAction? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MemoCardActionPopover(
            actions: const <MemoCardActionDescriptor>[
              MemoCardActionDescriptor(
                action: MemoCardAction.view,
                label: 'View',
                icon: Icons.visibility_outlined,
                section: MemoCardActionMenuSection.primary,
              ),
              MemoCardActionDescriptor(
                action: MemoCardAction.copy,
                label: 'Copy',
                icon: Icons.content_copy,
                section: MemoCardActionMenuSection.primary,
              ),
              MemoCardActionDescriptor(
                action: MemoCardAction.archive,
                label: 'Archive',
                icon: Icons.archive_outlined,
                section: MemoCardActionMenuSection.secondary,
              ),
            ],
            onSelected: (action) => selected = action,
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(selected, MemoCardAction.copy);
  });

  testWidgets('arrow down reaches actions in later menu sections', (
    tester,
  ) async {
    MemoCardAction? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MemoCardActionPopover(
            actions: const <MemoCardActionDescriptor>[
              MemoCardActionDescriptor(
                action: MemoCardAction.view,
                label: 'View',
                icon: Icons.visibility_outlined,
                section: MemoCardActionMenuSection.primary,
              ),
              MemoCardActionDescriptor(
                action: MemoCardAction.delete,
                label: 'Delete',
                icon: Icons.delete_outline,
                section: MemoCardActionMenuSection.danger,
                danger: true,
              ),
            ],
            onSelected: (action) => selected = action,
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(selected, MemoCardAction.delete);
  });
}
