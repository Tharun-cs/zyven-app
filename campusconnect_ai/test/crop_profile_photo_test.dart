import 'dart:convert';
import 'dart:typed_data';
import 'package:campusconnect_ai/features/profile/widgets/crop_profile_photo_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Minimal 1x1 transparent PNG bytes
final Uint8List kTransparentPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  testWidgets('CropProfilePhotoDialog renders crop preview, slider, nudge, rotate, and crop & set button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CropProfilePhotoDialog(imageBytes: kTransparentPng),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Crop Profile Photo'), findsOneWidget);
    expect(find.text('Drag image to position • Use slider to zoom & crop'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('Rotate 90°'), findsOneWidget);
    expect(find.text('Reset'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Crop & Set Profile'), findsOneWidget);

    // Tap Rotate 90
    await tester.tap(find.text('Rotate 90°'));
    await tester.pumpAndSettle();

    // Tap Reset
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    // Verify still mounted and healthy
    expect(find.text('Crop & Set Profile'), findsOneWidget);
  });
}
