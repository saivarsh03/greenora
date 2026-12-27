import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/theme/theme.dart';
import 'package:greenora/core/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrap(Widget child, {ThemeMode mode = ThemeMode.light}) {
    return MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      home: Scaffold(body: child),
    );
  }

  group('EcoStateViews', () {
    testWidgets('EcoEmptyState renders icon, text, and triggers action', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        wrap(
          EcoEmptyState(
            icon: Icons.yard_outlined,
            title: 'No items yet',
            message: 'Add something to get started.',
            actionLabel: 'Add item',
            onAction: () => tapped = true,
          ),
        ),
      );

      expect(find.text('No items yet'), findsOneWidget);
      expect(find.text('Add something to get started.'), findsOneWidget);
      await tester.tap(find.text('Add item'));
      expect(tapped, isTrue);
    });

    testWidgets('EcoErrorState renders cleanly in dark mode at 360px', (
      tester,
    ) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(360, 740);

      await tester.pumpWidget(
        wrap(
          EcoErrorState(
            title: 'Something went wrong',
            message: 'Please try again in a moment.',
            actionLabel: 'Retry',
            onAction: () {},
          ),
          mode: ThemeMode.dark,
        ),
      );

      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('EcoLoadingView renders compact loading indicator', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          const Padding(
            padding: EdgeInsets.all(16),
            child: EcoLoadingView(
              label: 'Loading selected photo...',
              compact: true,
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading selected photo...'), findsOneWidget);
    });
  });

  group('EcoFeedback', () {
    testWidgets('shows success, info, and error SnackBars', (tester) async {
      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (context) => Column(
              children: [
                TextButton(
                  onPressed: () =>
                      EcoFeedback.showSuccess(context, 'Saved successfully'),
                  child: const Text('Success'),
                ),
                TextButton(
                  onPressed: () => EcoFeedback.showInfo(context, 'Heads up'),
                  child: const Text('Info'),
                ),
                TextButton(
                  onPressed: () =>
                      EcoFeedback.showError(context, 'Action failed'),
                  child: const Text('Error'),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Success'));
      await tester.pump();
      expect(find.text('Saved successfully'), findsOneWidget);

      await tester.tap(find.text('Info'));
      await tester.pump();
      expect(find.text('Heads up'), findsOneWidget);

      await tester.tap(find.text('Error'));
      await tester.pump();
      expect(find.text('Action failed'), findsOneWidget);
    });

    testWidgets('confirm returns true on confirm and false on cancel', (
      tester,
    ) async {
      bool? lastResult;
      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                lastResult = await EcoFeedback.confirm(
                  context,
                  title: 'Delete item?',
                  message: 'This cannot be undone.',
                  confirmLabel: 'Delete',
                  isDestructive: true,
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(lastResult, isFalse);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(lastResult, isTrue);
    });
  });
}
