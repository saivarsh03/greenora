import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:greenora/app/theme/theme.dart';
import 'package:greenora/core/constants/app_constants.dart';
import 'package:greenora/core/services/storage_providers.dart';
import 'package:greenora/core/services/storage_service.dart';
import 'package:greenora/data/models/personal_task.dart';
import 'package:greenora/features/tasks/providers/tasks_providers.dart';
import 'package:greenora/features/tasks/screens/task_manager_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Widget buildScreen({ThemeMode mode = ThemeMode.light}) {
    return ProviderScope(
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode,
        home: const TaskManagerScreen(),
      ),
    );
  }

  group('TaskManagerScreen', () {
    testWidgets('displays separate Pending and Completed task sections', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      expect(find.text('My Gardening Tasks'), findsOneWidget);
      expect(find.text('1 of 3 tasks completed'), findsOneWidget);
      expect(find.text('Pending Tasks'), findsOneWidget);
      expect(find.text('Completed Tasks'), findsOneWidget);
      expect(find.text('Water balcony herbs & seedlings'), findsOneWidget);
      expect(find.text('Top-dress raised bed with mulch'), findsOneWidget);
    });

    testWidgets('adds a new task with validation and displays it in Pending', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.text('New Task'));
      await tester.pumpAndSettle();

      // Empty submit shows validation error
      final addBtn = find.widgetWithText(FilledButton, 'Add Task');
      await tester.ensureVisible(addBtn);
      await tester.pumpAndSettle();
      await tester.tap(addBtn);
      await tester.pumpAndSettle();
      expect(find.text('Task title is required'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Task Title *'),
        'Prune lavender border',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Description'),
        'Trim spent flower spikes above leaf nodes.',
      );
      await tester.ensureVisible(addBtn);
      await tester.pumpAndSettle();
      await tester.tap(addBtn);
      await tester.pumpAndSettle();

      expect(find.text('Prune lavender border'), findsOneWidget);
      expect(
        find.text('Trim spent flower spikes above leaf nodes.'),
        findsOneWidget,
      );
      expect(find.text('1 of 4 tasks completed'), findsOneWidget);
    });

    testWidgets('edits an existing task title and description', (tester) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      await tester.tap(
        find.byTooltip('Edit Water balcony herbs & seedlings'),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Task Title *'),
        'Deep-water patio herbs',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Description'),
        'Use rainwater can near roots at 6:30 AM.',
      );
      final saveBtn = find.widgetWithText(FilledButton, 'Save Changes');
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(find.text('Deep-water patio herbs'), findsOneWidget);
      expect(
        find.text('Use rainwater can near roots at 6:30 AM.'),
        findsOneWidget,
      );
    });

    testWidgets('marks pending task completed and deletes with confirmation', (
      tester,
    ) async {
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();
      expect(find.text('2 of 3 tasks completed'), findsOneWidget);

      await tester.tap(
        find.byTooltip('Delete Turn compost bin & add dry leaves'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Delete task?'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Turn compost bin & add dry leaves'), findsOneWidget);

      await tester.tap(
        find.byTooltip('Delete Turn compost bin & add dry leaves'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Turn compost bin & add dry leaves'), findsNothing);
    });

    test('persists full task data locally with SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final due = DateTime(2027, 1, 5);

      final c1 = ProviderContainer(
        overrides: [
          storageServiceProvider.overrideWithValue(
            SharedPrefsStorageService(prefs),
          ),
        ],
      );
      addTearDown(c1.dispose);
      c1.read(personalTasksProvider.notifier).addTask(
        title: 'Sow winter spinach',
        description: 'Plant 2 cm deep in compost-rich bed.',
        category: PersonalTaskCategory.planting,
        dueDate: due,
      );
      await Future<void>.delayed(Duration.zero);

      final c2 = ProviderContainer(
        overrides: [
          storageServiceProvider.overrideWithValue(
            SharedPrefsStorageService(prefs),
          ),
        ],
      );
      addTearDown(c2.dispose);
      final saved = c2.read(personalTasksProvider).first;
      expect(saved.title, 'Sow winter spinach');
      expect(saved.description, 'Plant 2 cm deep in compost-rich bed.');
      expect(saved.category, PersonalTaskCategory.planting);
      expect(saved.dueDate, due);
      expect(saved.isCompleted, isFalse);
    });

    test('recovers cleanly from corrupted task storage JSON', () async {
      final storage = InMemoryStorageService();
      await storage.setString(AppConstants.keyPersonalTasks, '{corrupt');

      final container = ProviderContainer(
        overrides: [storageServiceProvider.overrideWithValue(storage)],
      );
      addTearDown(container.dispose);

      expect(container.read(personalTasksProvider), isNotEmpty);
    });

    testWidgets('renders cleanly at 360px light and 1280px dark', (
      tester,
    ) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.view.devicePixelRatio = 1.0;

      for (final config in [
        (size: const Size(360, 740), mode: ThemeMode.light),
        (size: const Size(1280, 800), mode: ThemeMode.dark),
      ]) {
        tester.view.physicalSize = config.size;
        await tester.pumpWidget(buildScreen(mode: config.mode));
        await tester.pumpAndSettle();
        expect(find.text('My Gardening Tasks'), findsOneWidget);
        expect(find.text('Pending Tasks'), findsOneWidget);
      }
    });
  });
}
