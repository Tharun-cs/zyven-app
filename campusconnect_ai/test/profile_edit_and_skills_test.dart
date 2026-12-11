import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campusconnect_ai/features/auth/providers/auth_provider.dart';
import 'package:campusconnect_ai/features/profile/screens/profile_screen.dart';

void main() {
  group('AuthNotifier Profile & Skills Unit Tests', () {
    test('addSkill and removeSkill work correctly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(authProvider.notifier);

      // Add a unique skill
      notifier.addSkill('Rust');
      expect(container.read(authProvider).user.skills.contains('Rust'), isTrue);

      // Adding duplicate should not duplicate
      notifier.addSkill('Rust');
      expect(
        container
            .read(authProvider)
            .user
            .skills
            .where((s) => s == 'Rust')
            .length,
        equals(1),
      );

      // Remove skill
      notifier.removeSkill('Rust');
      expect(container.read(authProvider).user.skills.contains('Rust'), isFalse);
    });

    test('updateProfile updates all fields including skills atomically', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(authProvider.notifier);

      notifier.updateProfile(
        name: 'Jordan Rivera',
        college: 'MIT',
        year: 'Final Year 2026',
        degree: 'M.S. Artificial Intelligence',
        skills: ['Python', 'PyTorch', 'Kubernetes'],
      );

      final user = container.read(authProvider).user;
      expect(user.name, equals('Jordan Rivera'));
      expect(user.college, equals('MIT'));
      expect(user.year, equals('Final Year 2026'));
      expect(user.degree, equals('M.S. Artificial Intelligence'));
      expect(user.skills, equals(['Python', 'PyTorch', 'Kubernetes']));
    });
  });

  group('ProfileScreen Widget Tests', () {
    testWidgets('Renders Skills & Specializations with Add and Remove options',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProfileScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check header and skills chips on profile screen
      expect(find.text('Skills & Specializations'), findsOneWidget);
      expect(find.text('Flutter'), findsOneWidget);

      // Tap on Edit profile button
      final editButton = find.text('Edit');
      expect(editButton, findsOneWidget);
      await tester.tap(editButton);
      await tester.pumpAndSettle();

      // Inside Edit Profile sheet:
      expect(find.text('Edit Profile'), findsWidgets);
      expect(find.text('Add'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Degree & Major'), findsOneWidget);
      expect(find.text('College / University'), findsOneWidget);
      expect(find.text('Academic Year'), findsOneWidget);
      expect(find.textContaining('Save'), findsWidgets);
    });
  });
}
