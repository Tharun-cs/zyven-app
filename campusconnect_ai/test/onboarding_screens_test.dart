import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campusconnect_ai/app.dart';

void main() {
  testWidgets('Render and capture all 3 onboarding screens',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(780, 1600);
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

    // Verify page 1
    expect(find.text('Find Amazing Opportunities'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    // Tap Next to go to page 2
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Verify page 2
    expect(find.text('Connect with\nLike-minded People'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    // Tap Next to go to page 3
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Verify page 3
    expect(find.text('Build Your Future'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });
}
