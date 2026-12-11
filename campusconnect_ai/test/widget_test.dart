import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campusconnect_ai/app.dart';

void main() {
  testWidgets('CampusConnect AI smoke test: Welcome & Login verification',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      const ProviderScope(
        child: CampusConnectApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Initial screen is Welcome Onboarding
    expect(find.textContaining('Find Amazing Opportunities'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    // 2. Tap Skip to go to the Login screen
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    // 3. Verify Login Screen renders
    expect(find.textContaining('Welcome Back!'), findsOneWidget);
    expect(find.text('Email or Mobile'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);

    // 4. Tap Login to proceed to Home Dashboard
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    // 5. Verify Home Dashboard renders
    expect(find.text("Today's Focus"), findsOneWidget);
    expect(find.text("Opportunity Streak"), findsOneWidget);
  });
}
