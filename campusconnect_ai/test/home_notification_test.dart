import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campusconnect_ai/features/home/screens/home_screen.dart';
import 'package:campusconnect_ai/features/activity/providers/activity_provider.dart';

void main() {
  testWidgets('Home page notification button opens notifications sheet', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: HomeScreen(
            onNavigateToExplore: () {},
            onNavigateToActivity: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Zyven brand and notification button exist
    expect(find.text('Zyven'), findsOneWidget);
    final notificationButton = find.byIcon(Icons.notifications_none_rounded);
    expect(notificationButton, findsOneWidget);

    // Tap notification button
    await tester.tap(notificationButton);
    await tester.pumpAndSettle();

    // Verify NotificationsSheet is displayed with title and notifications
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Mark all read'), findsOneWidget);
    expect(find.textContaining('Shortlisted for TechNova Hackathon!'), findsOneWidget);
    expect(find.textContaining('New Team Invitation from Priya Sharma'), findsOneWidget);

    // Tap 'Mark all read'
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(container.read(activityProvider).unreadNotificationCount, 0);
  });
}
