import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campusconnect_ai/features/activity/models/activity_model.dart';
import 'package:campusconnect_ai/features/activity/providers/activity_provider.dart';
import 'package:campusconnect_ai/features/activity/screens/activity_screen.dart';

void main() {
  group('ActivityProvider Unit Tests', () {
    test('Initial state loads applications, teams, deadlines and notifications', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(activityProvider);
      expect(state.applicationsCount, greaterThan(0));
      expect(state.deadlines.isNotEmpty, isTrue);
      expect(state.notifications.isNotEmpty, isTrue);
      expect(state.timelineEvents.isNotEmpty, isTrue);
    });

    test('acceptInvitation updates team status and logs timeline event', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(activityProvider.notifier);
      final initialEventsCount =
          container.read(activityProvider).timelineEvents.length;

      notifier.acceptInvitation('team-act-1');

      final target = container
          .read(activityProvider)
          .teamActivities
          .firstWhere((t) => t.id == 'team-act-1');
      expect(target.status, equals(TeamActivityStatus.accepted));
      expect(
        container.read(activityProvider).timelineEvents.length,
        equals(initialEventsCount + 1),
      );
    });

    test('recordNewApplication logs external application with student-reported tag', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(activityProvider.notifier);
      final countBefore = container.read(activityProvider).applicationsCount;

      notifier.recordNewApplication(
        title: 'Flipkart GRiD 6.0',
        company: 'Flipkart',
        category: 'Hackathons',
        status: ApplicationActivityStatus.applied,
        notes: 'Submitted project proposal',
      );

      final state = container.read(activityProvider);
      expect(state.applicationsCount, equals(countBefore + 1));
      final newApp = state.applications.firstWhere((a) => a.title == 'Flipkart GRiD 6.0');
      expect(newApp.isStudentReported, isTrue);
      expect(newApp.company, equals('Flipkart'));
    });

    test('toggleDeadlineReminder toggles state', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(activityProvider.notifier);
      final itemBefore =
          container.read(activityProvider).deadlines.firstWhere((d) => d.id == 'dl-1');
      final valBefore = itemBefore.isReminderSet;

      notifier.toggleDeadlineReminder('dl-1');

      final itemAfter =
          container.read(activityProvider).deadlines.firstWhere((d) => d.id == 'dl-1');
      expect(itemAfter.isReminderSet, equals(!valBefore));
    });

    test('markAllNotificationsAsRead clears unread count', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(activityProvider.notifier);
      notifier.markAllNotificationsAsRead();

      expect(container.read(activityProvider).unreadNotificationCount, equals(0));
    });
  });

  group('ActivityScreen Widget Tests', () {
    testWidgets('Renders complete Activity page with overview cards and category tabs',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ActivityScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Header checks
      expect(find.text('Activity'), findsOneWidget);
      expect(find.text('Keep track of your progress.'), findsOneWidget);

      // 2. Overview cards
      expect(find.text('Applications'), findsWidgets);
      expect(find.text('Team Requests'), findsOneWidget);
      expect(find.text('Invitations'), findsWidgets);
      expect(find.text('Deadlines'), findsWidgets);

      // 3. Category filters
      expect(find.text('All Activity'), findsOneWidget);
      expect(find.text('Teams'), findsWidgets);

      // 4. Action buttons
      expect(find.textContaining('Record Application'), findsWidgets);
      expect(find.text('Approaching Deadlines'), findsOneWidget);
      expect(find.text('Tracked Applications'), findsOneWidget);
      expect(find.text('Recent Activity Timeline'), findsOneWidget);
    });

    testWidgets('Filtering by Applications displays application cards',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ActivityScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap on Applications overview card or tab
      await tester.tap(find.text('Applications').first);
      await tester.pumpAndSettle();

      // Check application title
      expect(find.text('AI Innovation Hackathon'), findsOneWidget);
      expect(find.text('Update Status'), findsWidgets);
      expect(find.text('View Opportunity'), findsWidgets);
    });
  });
}
