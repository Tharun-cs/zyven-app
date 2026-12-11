import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/animations/cc_animations.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/cc_buddy_avatar.dart';
import '../../opportunities/providers/opportunity_provider.dart';
import '../../opportunities/models/opportunity.dart';
import '../../auth/providers/auth_provider.dart';
import '../../activity/providers/activity_provider.dart';
import '../../activity/widgets/notifications_sheet.dart';
import '../models/streak_day.dart';
import '../providers/streak_provider.dart';
import '../widgets/streak_details_sheet.dart';

class HomeScreen extends ConsumerWidget {
  final VoidCallback onNavigateToExplore;
  final VoidCallback onNavigateToActivity;

  const HomeScreen({
    super.key,
    required this.onNavigateToExplore,
    required this.onNavigateToActivity,
  });

  void _openNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const NotificationsSheet(),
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
    return CCPressScale(
      onTap: onTap,
      scaleDown: 0.92,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: context.isDark ? AppColors.darkCard : bgColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: context.isDark ? AppColors.darkBorder : Colors.white,
                width: 1.5,
              ),
              boxShadow: context.isDark ? null : [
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

  Widget _buildQuickActionItem({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: CCPressScale(
        onTap: onTap,
        scaleDown: 0.92,
        child: Column(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: context.isDark ? AppColors.darkCard : bgColor,
                borderRadius: BorderRadius.circular(18),
                border: context.isDark ? Border.all(color: AppColors.darkBorder, width: 1) : null,
                boxShadow: context.isDark ? null : [
                  BoxShadow(
                    color: iconColor.withValues(alpha: 0.18),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Icon(icon, color: iconColor, size: 22),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: context.textPrimaryColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakDay({
    required BuildContext context,
    required StreakDay day,
    required VoidCallback onTap,
  }) {
    final isDone = day.isDone;
    final isToday = day.isToday;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Text(
            day.dayLetter,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
              color: isToday ? AppColors.primary : context.textMutedColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${day.dayOfMonth}',
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
              color: isToday ? AppColors.primary : context.textMutedColor.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: isDone
                  ? AppColors.primary
                  : (isToday
                      ? (context.isDark ? AppColors.darkSurfaceMuted : AppColors.pastelPurpleBg)
                      : (context.isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted)),
              shape: BoxShape.circle,
              border: Border.all(
                color: isDone
                    ? AppColors.primary
                    : (isToday
                        ? AppColors.primary
                        : (context.isDark ? AppColors.darkBorder : AppColors.border)),
                width: isToday ? 1.8 : 1.0,
              ),
            ),
            child: Center(
              child: isDone
                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                  : null, // Blank if no activity on that day!
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final oppState = ref.watch(opportunityProvider);
    final streakState = ref.watch(streakProvider);
    final activityState = ref.watch(activityProvider);

    // Auto-record today's activity when user is active in the app
    if (!streakState.isTodayDone) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(streakProvider.notifier).recordTodayActivity();
      });
    }

    final featuredOpp = oppState.featuredOpportunities.isNotEmpty
        ? oppState.featuredOpportunities.first
        : (oppState.approvedOpportunities.isNotEmpty
            ? oppState.approvedOpportunities.first
            : null);

    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(opportunityProvider.notifier).refreshOpportunities(),
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar: Zyven Text on Left, Action Icons on Right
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
                  Stack(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.notifications_none_rounded,
                          color: context.textPrimaryColor,
                          size: 24,
                        ),
                        onPressed: () => _openNotifications(context),
                      ),
                      if (activityState.unreadNotificationCount > 0)
                        Positioned(
                          top: 10,
                          right: 12,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.coral,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Greeting Header (Mockup Screen 6)
              CCFadeSlideIn(
                delay: const Duration(milliseconds: 40),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, ${authState.user.name.split(" ").first} 👋',
                            style: AppTypography.heading(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: context.textPrimaryColor,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Find your next big opportunity.',
                            style: AppTypography.description(
                              fontSize: 13.5,
                              color: context.textSecondaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    CCBuddyAvatar(
                      size: 46,
                      imageUrl: authState.user.avatarUrl,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Hero Banner Card: "Your future starts here" (Mockup Screen 6)
              CCFadeSlideIn(
                delay: const Duration(milliseconds: 90),
                child: CCPressScale(
                  onTap: onNavigateToExplore,
                  scaleDown: 0.98,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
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
                            Icons.rocket_launch_rounded,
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
                                'AI-POWERED PLATFORM',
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
                              'Your future\nstarts here',
                              style: TextStyle(
                                fontSize: 22,
                                height: 1.2,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Explore  •  Connect  •  Grow',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.95),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Category Quick Icons Row (All 6 Categories + Team Finding)
              CCFadeSlideIn(
                delay: const Duration(milliseconds: 140),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: [
                      _buildQuickCategoryItem(
                        context: context,
                        icon: Icons.code_rounded,
                        iconColor: AppColors.catHackathon,
                        bgColor: AppColors.catHackathonBg,
                        label: 'Hackathons',
                        onTap: () {
                          ref.read(opportunityProvider.notifier).setTypeFilter(OpportunityType.hackathon);
                          onNavigateToExplore();
                        },
                      ),
                      const SizedBox(width: 14),
                      _buildQuickCategoryItem(
                        context: context,
                        icon: Icons.business_center_rounded,
                        iconColor: AppColors.catInternship,
                        bgColor: AppColors.catInternshipBg,
                        label: 'Internships',
                        onTap: () {
                          ref.read(opportunityProvider.notifier).setTypeFilter(OpportunityType.internship);
                          onNavigateToExplore();
                        },
                      ),
                      const SizedBox(width: 14),
                      _buildQuickCategoryItem(
                        context: context,
                        icon: Icons.laptop_chromebook_rounded,
                        iconColor: const Color(0xFF10B981),
                        bgColor: AppColors.pastelGreenBg,
                        label: 'Workshops',
                        onTap: () {
                          ref.read(opportunityProvider.notifier).setTypeFilter(OpportunityType.workshop);
                          onNavigateToExplore();
                        },
                      ),
                      const SizedBox(width: 14),
                      _buildQuickCategoryItem(
                        context: context,
                        icon: Icons.school_rounded,
                        iconColor: AppColors.catScholarship,
                        bgColor: AppColors.catScholarshipBg,
                        label: 'Scholarships',
                        onTap: () {
                          ref.read(opportunityProvider.notifier).setTypeFilter(OpportunityType.scholarship);
                          onNavigateToExplore();
                        },
                      ),
                      const SizedBox(width: 14),
                      _buildQuickCategoryItem(
                        context: context,
                        icon: Icons.emoji_events_rounded,
                        iconColor: AppColors.coral,
                        bgColor: AppColors.pastelPinkBg,
                        label: 'Competitions',
                        onTap: () {
                          ref.read(opportunityProvider.notifier).setTypeFilter(OpportunityType.competition);
                          onNavigateToExplore();
                        },
                      ),
                      const SizedBox(width: 14),
                      _buildQuickCategoryItem(
                        context: context,
                        icon: Icons.event_available_rounded,
                        iconColor: AppColors.catEvent,
                        bgColor: AppColors.catEventBg,
                        label: 'Events',
                        onTap: () {
                          ref.read(opportunityProvider.notifier).setTypeFilter(OpportunityType.event);
                          onNavigateToExplore();
                        },
                      ),
                      const SizedBox(width: 14),
                      _buildQuickCategoryItem(
                        context: context,
                        icon: Icons.group_add_rounded,
                        iconColor: const Color(0xFF10B981),
                        bgColor: const Color(0xFFE8FBF0),
                        label: 'Team Finding',
                        onTap: () => context.push('/teams'),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Section 1: "Today's Focus" [View all]
              CCFadeSlideIn(
                delay: const Duration(milliseconds: 190),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Today's Focus",
                          style: AppTypography.sectionHeading(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: context.textPrimaryColor,
                          ),
                        ),
                        GestureDetector(
                          onTap: onNavigateToExplore,
                          child: Text(
                            'View all',
                            style: AppTypography.button(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (featuredOpp != null)
                      CCPressScale(
                        onTap: () => context.push('/opportunity/${featuredOpp.id}'),
                        scaleDown: 0.97,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: context.cardBg,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: context.isDark ? null : AppColors.softShadow,
                            border: Border.all(color: context.borderColor, width: 1),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: AppColors.pastelOrangeBg,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.menu_book_rounded,
                                    color: AppColors.primary,
                                    size: 24,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      featuredOpp.title,
                                      style: AppTypography.cardTitle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: context.textPrimaryColor,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${featuredOpp.organizer} • Due ${featuredOpp.deadline}',
                                      style: AppTypography.description(
                                        fontSize: 12,
                                        color: context.textSecondaryColor,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 8),
                                    // Progress Bar
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: LinearProgressIndicator(
                                        value: 0.75,
                                        minHeight: 5,
                                        backgroundColor: context.isDark ? AppColors.darkSurfaceMuted : AppColors.lavender,
                                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '45 min / 60 min',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: context.textMutedColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 14),
                              // Circular percentage badge
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.primary, width: 3),
                                ),
                                child: Center(
                                  child: Text(
                                    '75%',
                                    style: AppTypography.statistic(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Section 2: Opportunity Streak (Dynamic real tracking)
              CCFadeSlideIn(
                delay: const Duration(milliseconds: 240),
                child: CCPressScale(
                  onTap: () => StreakDetailsSheet.show(context),
                  scaleDown: 0.98,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: context.isDark ? null : AppColors.softShadow,
                      border: Border.all(color: context.borderColor, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Opportunity Streak',
                              style: AppTypography.cardTitle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: context.textPrimaryColor,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Tap to inspect',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: context.textMutedColor,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 16,
                                  color: context.textMutedColor,
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Text('🔥 ', style: TextStyle(fontSize: 16)),
                            Text(
                              '${streakState.streakCount}',
                              style: AppTypography.statistic(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: context.textPrimaryColor,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              streakState.streakCount == 1 ? 'day in a row!' : 'days in a row!',
                              style: TextStyle(
                                fontSize: 12,
                                color: context.textSecondaryColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.pastelOrangeBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '+${streakState.earnedXp} XP',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.pastelOrangeText,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        // Weekly Day Tracker (Real calendar days, ticks when worked, blank when not)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: streakState.currentWeekDays.map((day) {
                            return _buildStreakDay(
                              context: context,
                              day: day,
                              onTap: () => StreakDetailsSheet.show(context),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Section 4: Quick Actions (Pomodoro, To-Do List, Notes, Flashcards)
              CCFadeSlideIn(
                delay: const Duration(milliseconds: 290),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick Actions',
                      style: AppTypography.sectionHeading(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: context.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildQuickActionItem(
                          context: context,
                          icon: Icons.timer_outlined,
                          iconColor: const Color(0xFFEF4444),
                          bgColor: const Color(0xFFFFEDEC),
                          label: 'Focus Timer',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Focus Timer started! 25 min Pomodoro active.')),
                            );
                          },
                        ),
                        _buildQuickActionItem(
                          context: context,
                          icon: Icons.checklist_rounded,
                          iconColor: AppColors.primary,
                          bgColor: AppColors.pastelOrangeBg,
                          label: 'Teams',
                          onTap: () => context.push('/teams'),
                        ),
                        _buildQuickActionItem(
                          context: context,
                          icon: Icons.sticky_note_2_outlined,
                          iconColor: const Color(0xFFF59E0B),
                          bgColor: AppColors.pastelOrangeBg,
                          label: 'Applications',
                          onTap: onNavigateToActivity,
                        ),
                        _buildQuickActionItem(
                          context: context,
                          icon: Icons.flash_on_rounded,
                          iconColor: const Color(0xFF10B981),
                          bgColor: AppColors.pastelGreenBg,
                          label: 'AI Coach',
                          onTap: () => context.push('/ai-assistant'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
