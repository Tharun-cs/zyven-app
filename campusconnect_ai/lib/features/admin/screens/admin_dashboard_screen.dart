import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/cc_buddy_avatar.dart';
import '../../opportunities/models/opportunity.dart';
import '../../opportunities/providers/opportunity_provider.dart';
import '../../teams/providers/team_provider.dart';
import '../providers/admin_provider.dart';

class AdminDashboardScreen extends ConsumerWidget {
  final VoidCallback? onSwitchToOpportunities;
  final VoidCallback? onSwitchToApprovals;
  final VoidCallback? onSwitchToReports;

  const AdminDashboardScreen({
    super.key,
    this.onSwitchToOpportunities,
    this.onSwitchToApprovals,
    this.onSwitchToReports,
  });

  Widget _buildTypeIcon(OpportunityType type) {
    IconData icon = Icons.business_center_rounded;
    Color color = AppColors.primary;
    Color bg = AppColors.pastelOrangeBg;

    switch (type) {
      case OpportunityType.hackathon:
        icon = Icons.terminal_rounded;
        color = AppColors.catHackathon;
        bg = AppColors.catHackathonBg;
        break;
      case OpportunityType.internship:
        icon = Icons.work_outline_rounded;
        color = AppColors.catInternship;
        bg = AppColors.catInternshipBg;
        break;
      case OpportunityType.workshop:
        icon = Icons.psychology_rounded;
        color = AppColors.pastelGreenText;
        bg = AppColors.pastelGreenBg;
        break;
      case OpportunityType.scholarship:
        icon = Icons.school_rounded;
        color = AppColors.catScholarship;
        bg = AppColors.catScholarshipBg;
        break;
      case OpportunityType.competition:
        icon = Icons.emoji_events_rounded;
        color = AppColors.coral;
        bg = AppColors.pastelPinkBg;
        break;
      case OpportunityType.event:
        icon = Icons.event_available_rounded;
        color = AppColors.catEvent;
        bg = AppColors.catEventBg;
        break;
    }

    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }

  Widget _buildQuickCategoryItem({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String label,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : bgColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : Colors.white,
                width: 1.5,
              ),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: iconColor.withValues(alpha: 0.18),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Center(
              child: Icon(icon, color: iconColor, size: 26),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: context.textPrimaryColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final oppState = ref.watch(opportunityProvider);
    final adminState = ref.watch(adminProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final publishedCount = oppState.allOpportunities.where((o) => o.reviewStatus == 'approved').length;
    final pendingOpps = oppState.allOpportunities.where((o) => o.reviewStatus == 'pending').toList();
    final totalStudents = adminState.students.length;
    final activeTeams = ref.watch(teamProvider).teams.length;
    final upcomingDeadlines = oppState.allOpportunities
        .where((o) => !o.isExpired && o.reviewStatus == 'approved')
        .take(2)
        .toList();

    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: isDark ? AppColors.darkCard : Colors.white,
          onRefresh: () async {
            await ref.read(opportunityProvider.notifier).refreshOpportunities();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 95),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Bar: Zyven Gradient Brand on Left, Notifications & Settings on Right
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: ShaderMask(
                        shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
                        child: Text(
                          'Zyven',
                          style: AppTypography.appName(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: -0.8,
                          ),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Icon(
                                Icons.notifications_none_rounded,
                                color: context.textPrimaryColor,
                                size: 24,
                              ),
                              if (adminState.unreadNotificationsCount > 0)
                                Positioned(
                                  top: -2,
                                  right: -2,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: AppColors.coral,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '${adminState.unreadNotificationsCount}',
                                      style: const TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          onPressed: () => context.push('/admin/notifications'),
                          tooltip: 'Admin Notifications',
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.settings_outlined,
                            color: context.textPrimaryColor,
                            size: 22,
                          ),
                          onPressed: () => context.push('/admin/settings'),
                          tooltip: 'Settings',
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Greeting Header (Identical to Student Home pattern)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, Administrator 👋',
                            style: AppTypography.heading(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: context.textPrimaryColor,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Platform Operations & Insights',
                            style: AppTypography.description(
                              fontSize: 13.5,
                              color: context.textSecondaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const CCBuddyAvatar(size: 46),
                  ],
                ),

                const SizedBox(height: 16),

                // Maintenance Notice if active
                if (adminState.isMaintenanceMode)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurfaceMuted : AppColors.warningLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.warningText.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.warning_amber_rounded, color: AppColors.warningText, size: 22),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Maintenance Mode is Active: Student submissions temporarily paused.',
                            style: TextStyle(
                              color: AppColors.warningText,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Hero Banner Card: Matching Student "Your future starts here"
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFF8B5E),
                        Color(0xFFFF5E36),
                        Color(0xFFE84B20),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -10,
                        bottom: -15,
                        child: Icon(
                          Icons.admin_panel_settings_rounded,
                          size: 96,
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'ADMIN OPERATIONS CENTER',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Empowering campus\nexcellence.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              height: 1.15,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${pendingOpps.length} submissions pending  •  $publishedCount live opportunities',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 14),
                          GestureDetector(
                            onTap: onSwitchToApprovals ?? () => context.push('/admin/approvals'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.08),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Text(
                                    'Review Submissions',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(Icons.arrow_forward_rounded, color: AppColors.primary, size: 14),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // Section Title: Platform Health Metrics
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Platform Health',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: context.textPrimaryColor,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      'Live Metrics',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: context.textSecondaryColor,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // KPI Statistics Grid (Student style cards)
                _buildMetricGrid(
                  totalStudents: totalStudents,
                  publishedOpps: publishedCount,
                  pendingApprovals: pendingOpps.length,
                  activeTeams: activeTeams,
                  context: context,
                ),

                const SizedBox(height: 24),

                // Quick Operations Category Icons
                Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: context.textPrimaryColor,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      _buildQuickCategoryItem(
                        context: context,
                        icon: Icons.add_circle_outline_rounded,
                        iconColor: AppColors.primary,
                        bgColor: AppColors.pastelOrangeBg,
                        label: 'Add Opp',
                        onTap: () => context.push('/admin/opportunities/add'),
                      ),
                      const SizedBox(width: 14),
                      _buildQuickCategoryItem(
                        context: context,
                        icon: Icons.fact_check_rounded,
                        iconColor: const Color(0xFFD97706),
                        bgColor: const Color(0xFFFEF3C7),
                        label: 'Approvals',
                        onTap: onSwitchToApprovals ?? () => context.push('/admin/approvals'),
                      ),
                      const SizedBox(width: 14),
                      _buildQuickCategoryItem(
                        context: context,
                        icon: Icons.school_rounded,
                        iconColor: const Color(0xFF2563EB),
                        bgColor: AppColors.pastelBlueBg,
                        label: 'Students',
                        onTap: () => context.push('/admin/students'),
                      ),
                      const SizedBox(width: 14),
                      _buildQuickCategoryItem(
                        context: context,
                        icon: Icons.groups_rounded,
                        iconColor: const Color(0xFF7C3AED),
                        bgColor: AppColors.pastelPurpleBg,
                        label: 'Teams',
                        onTap: () => context.push('/admin/teams'),
                      ),
                      const SizedBox(width: 14),
                      _buildQuickCategoryItem(
                        context: context,
                        icon: Icons.shield_outlined,
                        iconColor: const Color(0xFFDC2626),
                        bgColor: AppColors.pastelPinkBg,
                        label: 'Reports',
                        onTap: onSwitchToReports ?? () => context.push('/admin/reports'),
                      ),
                      const SizedBox(width: 14),
                      _buildQuickCategoryItem(
                        context: context,
                        icon: Icons.analytics_outlined,
                        iconColor: const Color(0xFF059669),
                        bgColor: AppColors.pastelGreenBg,
                        label: 'Analytics',
                        onTap: () => context.push('/admin/analytics'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Pending Approvals Spotlight
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pending Submissions',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: context.textPrimaryColor,
                        letterSpacing: -0.3,
                      ),
                    ),
                    if (onSwitchToApprovals != null)
                      GestureDetector(
                        onTap: onSwitchToApprovals,
                        child: const Text(
                          'View All',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (pendingOpps.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: isDark ? AppColors.darkBorder : AppColors.border,
                      ),
                      boxShadow: isDark ? null : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.02),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: AppColors.pastelGreenBg,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 28),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'All Caught Up!',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: context.textPrimaryColor,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'No opportunities waiting for review right now.',
                            style: TextStyle(
                              color: context.textSecondaryColor,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...pendingOpps.take(2).map((opp) => _buildPendingCard(opp, context, ref)),

                const SizedBox(height: 24),

                // Upcoming Critical Deadlines
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Approaching Deadlines',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: context.textPrimaryColor,
                        letterSpacing: -0.3,
                      ),
                    ),
                    GestureDetector(
                      onTap: onSwitchToOpportunities ?? () => context.push('/admin/opportunities'),
                      child: const Text(
                        'All Listings',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...upcomingDeadlines.map((opp) => _buildDeadlinesCard(opp, context)),

                const SizedBox(height: 24),

                // Recent Audit Activity Log
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Activity',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: context.textPrimaryColor,
                        letterSpacing: -0.3,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => context.push('/admin/logs'),
                      child: const Text(
                        'Audit Logs',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildRecentActivityList(adminState.activityLogs.take(3).toList(), context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricGrid({
    required int totalStudents,
    required int publishedOpps,
    required int pendingApprovals,
    required int activeTeams,
    required BuildContext context,
  }) {
    return LayoutBuilder(
      builder: (ctx, constraints) {
        final cardWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _buildStatCard(
              title: 'Total Students',
              value: '$totalStudents',
              subtitle: 'Active accounts',
              icon: Icons.school_rounded,
              color: const Color(0xFF2563EB),
              bgColor: AppColors.pastelBlueBg,
              width: cardWidth,
              context: context,
              onTap: () => context.push('/admin/students'),
            ),
            _buildStatCard(
              title: 'Published Opps',
              value: '$publishedOpps',
              subtitle: 'Verified & live',
              icon: Icons.layers_rounded,
              color: const Color(0xFF16A34A),
              bgColor: AppColors.pastelGreenBg,
              width: cardWidth,
              context: context,
              onTap: onSwitchToOpportunities ?? () => context.push('/admin/opportunities'),
            ),
            _buildStatCard(
              title: 'Pending Review',
              value: '$pendingApprovals',
              subtitle: 'Awaiting moderation',
              icon: Icons.hourglass_top_rounded,
              color: AppColors.primary,
              bgColor: AppColors.pastelOrangeBg,
              width: cardWidth,
              context: context,
              onTap: onSwitchToApprovals ?? () => context.push('/admin/approvals'),
            ),
            _buildStatCard(
              title: 'Active Teams',
              value: '$activeTeams',
              subtitle: 'Student pods',
              icon: Icons.groups_rounded,
              color: const Color(0xFF7C3AED),
              bgColor: AppColors.pastelPurpleBg,
              width: cardWidth,
              context: context,
              onTap: () => context.push('/admin/teams'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color bgColor,
    required double width,
    required BuildContext context,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.border,
            width: 1.1,
          ),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurfaceMuted : bgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(icon, color: color, size: 20),
                  ),
                ),
                Text(
                  value,
                  style: AppTypography.statistic(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: context.textPrimaryColor,
                    letterSpacing: -0.4,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: AppTypography.cardTitle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: context.textPrimaryColor,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.secondary(
                fontSize: 11,
                color: context.textSecondaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingCard(Opportunity opp, BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
          width: 1.1,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTypeIcon(opp.type),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.pastelOrangeBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              opp.type.singularLabel.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.4)),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.hourglass_top_rounded, size: 10, color: Color(0xFFD97706)),
                                SizedBox(width: 3),
                                Text(
                                  'Needs Review',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFD97706),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        opp.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimaryColor,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Icon(Icons.business_rounded, size: 13, color: context.textSecondaryColor),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              opp.organizer,
                              style: TextStyle(fontSize: 12, color: context.textSecondaryColor),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              opp.mode,
                              style: TextStyle(fontSize: 10, color: context.textSecondaryColor, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => context.push('/admin/approvals/${opp.id}'),
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
                      ),
                      child: Center(
                        child: Text(
                          'Inspect Details',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimaryColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      ref.read(opportunityProvider.notifier).approveOpportunity(opp.id);
                      ref.read(adminProvider.notifier).logCustomAction(
                        'Approved Opportunity',
                        opp.title,
                        'Approved via quick dashboard action',
                        'Approval',
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Approved "${opp.title}"! 🎉'),
                          backgroundColor: AppColors.primary,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    },
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: AppColors.sunsetCtaGradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_rounded, color: Colors.white, size: 16),
                          SizedBox(width: 6),
                          Text(
                            'Approve',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeadlinesCard(Opportunity opp, BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.pastelOrangeBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(
              child: Icon(Icons.alarm_rounded, color: AppColors.primary, size: 22),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  opp.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: context.textPrimaryColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Closes on ${opp.deadline}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: context.textSecondaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => context.push('/admin/opportunities/details/${opp.id}'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceMuted : AppColors.pastelOrangeBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Manage',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivityList(List<dynamic> logs, BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: logs.map((log) {
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.pastelOrangeBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.history_rounded, size: 16, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${log.action}: ${log.target}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: context.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      log.details,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: context.textSecondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                log.timestamp,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: context.textMutedColor,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
