import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campusconnect_ai/app.dart';
import 'package:campusconnect_ai/features/opportunities/providers/opportunity_provider.dart';
import 'package:campusconnect_ai/features/teams/providers/team_provider.dart';

void main() {
  testWidgets('Full User Workflow & Riverpod State Verification',
      (WidgetTester tester) async {
    // Set phone size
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
        child: const CampusConnectApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 0. Welcome & Login flow
    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    // 1. Home Dashboard checks (ZenZ Theme)
    expect(find.text("Today's Focus"), findsOneWidget);
    expect(find.text("Opportunity Streak"), findsOneWidget);
    expect(find.text("Quick Actions"), findsOneWidget);

    // 2. Explore Tab Navigation
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Smart Opportunity Planner'), findsOneWidget);
    expect(find.text('Personalized Study & Hack Plan'), findsOneWidget);

    // 3. Teams Tab Navigation5
    await tester.tap(find.text('Teams'));
    await tester.pumpAndSettle();
    expect(find.text('Find Your Team'), findsOneWidget);
    expect(find.text('AI & ML Dream Team'), findsOneWidget);

    // 4. Test Join Team action
    expect(find.text('Join Team'), findsWidgets);
    await tester.tap(find.text('Join Team').first);
    await tester.pumpAndSettle();
    expect(container.read(teamProvider).teams.first.hasRequestedToJoin, isTrue);

    // 5. Activity Tab Navigation
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Keep track of your progress.'), findsOneWidget);
    expect(find.text('Applications'), findsWidgets);

    // 6. Profile Tab Navigation
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Alex Johnson'), findsOneWidget);
    expect(find.text('B.Tech Computer Science'), findsOneWidget);
    expect(find.text('Applications'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Teams'), findsWidgets);

    // 7. Test Opportunity Provider bookmarking
    container.read(opportunityProvider.notifier).toggleSave('opp-1');
    expect(
      container
          .read(opportunityProvider)
          .allOpportunities
          .firstWhere((o) => o.id == 'opp-1')
          .isSaved,
      isTrue,
    );

    // 8. Test Admin Opportunity Approval
    final pendingCountBefore =
        container.read(opportunityProvider).pendingAdminReview.length;
    final firstPending =
        container.read(opportunityProvider).pendingAdminReview.first;
    container.read(opportunityProvider.notifier).approveOpportunity(firstPending.id);

    expect(
      container.read(opportunityProvider).pendingAdminReview.length,
      equals(pendingCountBefore - 1),
    );
  });
}
