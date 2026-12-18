import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masterdocumentreader/widgets/discard_changes_guard.dart';

void main() {
  testWidgets('changed tool asks before back and supports both choices', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => const _GuardedTool(hasChanges: true),
                ),
              ),
              child: const Text('Open tool'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open tool'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Tool screen'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Open tool'), findsOneWidget);
    expect(find.text('Tool screen'), findsNothing);
  });

  testWidgets('unchanged tool exits without a discard prompt', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => const _GuardedTool(hasChanges: false),
                ),
              ),
              child: const Text('Open tool'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open tool'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Open tool'), findsOneWidget);
    expect(find.text('Discard changes?'), findsNothing);
  });
}

class _GuardedTool extends StatelessWidget {
  const _GuardedTool({required this.hasChanges});

  final bool hasChanges;

  @override
  Widget build(BuildContext context) => DiscardChangesGuard(
    hasChanges: hasChanges,
    child: Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: const Center(child: Text('Tool screen')),
    ),
  );
}
