import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/animations/cc_animations.dart';
import '../../../core/widgets/cc_bottom_nav.dart';
import '../providers/admin_provider.dart';
import '../../opportunities/providers/opportunity_provider.dart';
import 'admin_dashboard_screen.dart';
import 'opportunity_management_screen.dart';
import 'pending_approvals_screen.dart';
import 'reports_moderation_screen.dart';
import 'admin_profile_screen.dart';

class AdminShellScreen extends ConsumerStatefulWidget {
  final int initialTab;

  const AdminShellScreen({super.key, this.initialTab = 0});

  @override
  ConsumerState<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends ConsumerState<AdminShellScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab.clamp(0, 4);
  }

  @override
  void didUpdateWidget(covariant AdminShellScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      setState(() {
        _currentIndex = widget.initialTab.clamp(0, 4);
      });
    }
  }

  void _onTabSelected(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final oppState = ref.watch(opportunityProvider);
    final adminState = ref.watch(adminProvider);

    final pendingApprovalsCount = oppState.allOpportunities.where((o) => o.reviewStatus == 'pending').length;
    final pendingReportsCount = adminState.pendingReportsCount;

    final screens = [
      AdminDashboardScreen(
        onSwitchToOpportunities: () => _onTabSelected(1),
        onSwitchToApprovals: () => _onTabSelected(2),
        onSwitchToReports: () => _onTabSelected(3),
      ),
      const OpportunityManagementScreen(),
      const PendingApprovalsScreen(),
      const ReportsModerationScreen(),
      const AdminProfileScreen(),
    ];

    final adminTabs = [
      const CCNavTabItem(
        icon: Icons.dashboard_outlined,
        activeIcon: Icons.dashboard_rounded,
        label: 'Dashboard',
      ),
      const CCNavTabItem(
        icon: Icons.local_activity_outlined,
        activeIcon: Icons.local_activity_rounded,
        label: 'Opportunities',
      ),
      CCNavTabItem(
        icon: Icons.fact_check_outlined,
        activeIcon: Icons.fact_check_rounded,
        label: 'Approvals',
        badgeCount: pendingApprovalsCount,
        badgeColor: const Color(0xFFF59E0B),
      ),
      CCNavTabItem(
        icon: Icons.shield_outlined,
        activeIcon: Icons.shield_rounded,
        label: 'Reports',
        badgeCount: pendingReportsCount,
        badgeColor: const Color(0xFFEF4444),
      ),
      const CCNavTabItem(
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: 'Profile',
      ),
    ];

    return Scaffold(
      backgroundColor: context.bg,
      body: FadeIndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: CCBottomNav(
        currentIndex: _currentIndex,
        onTap: _onTabSelected,
        items: adminTabs,
      ),
    );
  }
}
