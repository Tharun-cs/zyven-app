import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:campusconnect_ai/features/auth/providers/auth_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Profile photo and details are permanently persisted for specific email', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(authProvider.notifier);

    // 1. Sign in with test email
    await notifier.signIn('alex.johnson@gmail.com', 'password123');
    expect(container.read(authProvider).user.email, 'alex.johnson@gmail.com');

    // 2. Set custom avatar photo (base64 data URI)
    const testAvatar = 'data:image/jpeg;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';
    await notifier.updateAvatar(testAvatar);
    await notifier.updateProfile(
      name: 'Alex Johnson Updated',
      college: 'MIT University',
      degree: 'M.Tech AI & Robotics',
      year: 'Final Year',
      skills: ['Flutter', 'Python', 'PyTorch'],
    );

    expect(container.read(authProvider).user.avatarUrl, testAvatar);
    expect(container.read(authProvider).user.name, 'Alex Johnson Updated');

    // Allow async persistence to write
    await Future.delayed(const Duration(milliseconds: 100));

    // 3. Create a brand new container (simulating app restart / reload)
    final freshContainer = ProviderContainer();
    addTearDown(freshContainer.dispose);

    // Sign in with the same email
    await freshContainer.read(authProvider.notifier).signIn('alex.johnson@gmail.com', 'password123');

    // Wait for async load from SharedPreferences
    await Future.delayed(const Duration(milliseconds: 100));

    // 4. Verify profile photo and all data were restored permanently
    final restoredUser = freshContainer.read(authProvider).user;
    expect(restoredUser.email, 'alex.johnson@gmail.com');
    expect(restoredUser.avatarUrl, testAvatar);
    expect(restoredUser.name, 'Alex Johnson Updated');
    expect(restoredUser.college, 'MIT University');
    expect(restoredUser.degree, 'M.Tech AI & Robotics');
    expect(restoredUser.year, 'Final Year');
    expect(restoredUser.skills, contains('PyTorch'));
  });
}
