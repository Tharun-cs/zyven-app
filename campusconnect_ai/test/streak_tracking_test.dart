import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campusconnect_ai/features/home/providers/streak_provider.dart';
import 'package:campusconnect_ai/features/home/screens/home_screen.dart';

void main() {
  group('Streak Tracking & Calculation Tests', () {
    test('Initial state provides 12-day streak baseline with real dates', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final streakState = container.read(streakProvider);
      expect(streakState.streakCount, equals(12));
      expect(streakState.isTodayDone, isTrue);
      expect(streakState.currentWeekDays.length, equals(7));

      // Today should be marked as done (ticked)
      final todayItem = streakState.currentWeekDays.firstWhere((d) => d.isToday);
      expect(todayItem.isDone, isTrue);
    });

    test('Missing a day leaves it blank and resets/updates streak correctly', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final streakNotifier = container.read(streakProvider.notifier);

      // Verify streak is 12 initially
      expect(container.read(streakProvider).streakCount, equals(12));

      // If yesterday was NOT used (missed day):
      final yesterday = today.subtract(const Duration(days: 1));
      await streakNotifier.setDayActive(yesterday, false);

      // Yesterday should now be blank (isDone == false)
      final updatedState = container.read(streakProvider);
      final yesterdayKey = StreakNotifier.formatDate(yesterday);
      expect(updatedState.activeDates.contains(yesterdayKey), isFalse);

      // With yesterday missed, streak from yesterday backwards is broken.
      // Today is active, so streak is 1 day in a row.
      expect(updatedState.streakCount, equals(1));

      // Re-activating yesterday restores consecutive sequence
      await streakNotifier.setDayActive(yesterday, true);
      expect(container.read(streakProvider).streakCount, equals(12));
    });

    test('Calendar days correctly map to real week Mon through Sun', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final weekDays = container.read(streakProvider).currentWeekDays;
      expect(weekDays.length, equals(7));

      const expectedLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
      for (int i = 0; i < 7; i++) {
        expect(weekDays[i].dayLetter, equals(expectedLetters[i]));
      }

      // Exactly one day must be flagged as today
      final todayMatches = weekDays.where((d) => d.isToday).toList();
      expect(todayMatches.length, equals(1));
    });
  });

  group('HomeScreen Streak Widget Verification', () {
    testWidgets('Renders ticks for active days and blank circles for inactive days',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: HomeScreen(
                onNavigateToExplore: () {},
                onNavigateToActivity: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check Opportunity Streak header and streak counter
      expect(find.text('Opportunity Streak'), findsOneWidget);
      expect(find.text('12'), findsWidgets);
      expect(find.text('days in a row!'), findsOneWidget);

      // Verify ticks (Icons.check_rounded) are present for active days
      final checkIcons = find.byIcon(Icons.check_rounded);
      expect(checkIcons, findsWidgets);

      // Tap on streak card opens StreakDetailsSheet
      await tester.tap(find.text('Opportunity Streak'));
      await tester.pumpAndSettle();

      expect(find.text("This Week's Activity"), findsOneWidget);
      expect(find.textContaining('Work in the app daily to get a tick'), findsOneWidget);
    });
  });
}
