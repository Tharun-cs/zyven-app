import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/animations/cc_animations.dart';
import '../../../core/widgets/cc_bottom_nav.dart';
import 'home_screen.dart';
import '../../explore/screens/explore_screen.dart';
import '../../teams/screens/find_team_screen.dart';
import '../../activity/screens/activity_screen.dart';
import '../../activity/providers/activity_provider.dart';
import '../../profile/screens/profile_screen.dart';

class MainShellScreen extends ConsumerStatefulWidget {
  final int initialIndex;

  const MainShellScreen({super.key, this.initialIndex = 0});

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unreadCount = ref.watch(activityProvider).unreadNotificationCount;

    final screens = [
      HomeScreen(
        onNavigateToExplore: () => _onTabTapped(1),
        onNavigateToActivity: () => _onTabTapped(3),
      ),
      const ExploreScreen(),
      const FindTeamScreen(),
      const ActivityScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: FadeIndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: CCBottomNav(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        unreadCount: unreadCount,
      ),
    );
  }
}
