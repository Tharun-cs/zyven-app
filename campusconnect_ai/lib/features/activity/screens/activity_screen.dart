import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../models/activity_model.dart';
import '../providers/activity_provider.dart';
import '../widgets/record_application_dialog.dart';
import '../widgets/status_update_dialog.dart';

class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openRecordApplication(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const RecordApplicationDialog(),
    );
  }

  void _openStatusUpdate(BuildContext context, TrackedApplication app) {
    showDialog(
      context: context,
      builder: (_) => StatusUpdateDialog(application: app),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(activityProvider);
    final notifier = ref.read(activityProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 400));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 90),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header: Title, Subtitle, Notification Bell, Avatar, Activity Summary
                _buildHeader(context, state, isDark),
                const SizedBox(height: 16),

                // 2. Overview Cards (4 Interactive Stat Cards)
                _buildOverviewCards(state, notifier, isDark),
                const SizedBox(height: 18),

                // 3. Activity Categories (Horizontal Filter Bar)
                _buildCategoryTabs(state, notifier, isDark),
                const SizedBox(height: 14),

                // 4. Search & Filter Bar
                _buildSearchAndFilters(state, notifier, isDark),
                const SizedBox(height: 18),

                // 5. Dynamic Content Section based on selected category
                _buildDynamicContent(state, notifier, isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    ActivityState state,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Activity',
          style: AppTypography.pageTitle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.6,
            color: isDark
                ? AppColors.darkTextPrimary
                : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Keep track of your progress.',
          style: AppTypography.description(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewCards(
    ActivityState state,
    ActivityNotifier notifier,
    bool isDark,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 10) / 2;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _buildStatCard(
              title: 'Applications',
              count: '${state.applicationsCount}',
              subtitle: 'Tracked & logged',
              icon: Icons.assignment_turned_in_rounded,
              color: const Color(0xFF0284C7),
              bg: AppColors.pastelBlueBg,
              width: cardWidth,
              isSelected: state.selectedCategory == ActivityCategory.applications,
              isDark: isDark,
              onTap: () => notifier.setCategory(ActivityCategory.applications),
            ),
            _buildStatCard(
              title: 'Team Requests',
              count: '${state.pendingTeamRequestsCount}',
              subtitle: 'Sent & waiting',
              icon: Icons.group_add_rounded,
              color: const Color(0xFF16A34A),
              bg: AppColors.pastelGreenBg,
              width: cardWidth,
              isSelected: state.selectedCategory == ActivityCategory.teams,
              isDark: isDark,
              onTap: () => notifier.setCategory(ActivityCategory.teams),
            ),
            _buildStatCard(
              title: 'Invitations',
              count: '${state.pendingInvitationsCount}',
              subtitle: 'Awaiting reply',
              icon: Icons.mark_email_unread_rounded,
              color: AppColors.primary,
              bg: AppColors.pastelOrangeBg,
              width: cardWidth,
              isSelected: state.selectedCategory == ActivityCategory.invitations,
              isDark: isDark,
              onTap: () => notifier.setCategory(ActivityCategory.invitations),
            ),
            _buildStatCard(
              title: 'Deadlines',
              count: '${state.approachingDeadlinesCount}',
              subtitle: 'Approaching soon',
              icon: Icons.hourglass_top_rounded,
              color: const Color(0xFFDC2626),
              bg: AppColors.pastelPinkBg,
              width: cardWidth,
              isSelected: state.selectedCategory == ActivityCategory.deadlines,
              isDark: isDark,
              onTap: () => notifier.setCategory(ActivityCategory.deadlines),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard({
    required String title,
    required String count,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color bg,
    required double width,
    required bool isSelected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: width,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : (isDark ? AppColors.darkBorder : AppColors.border),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.18),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : (isDark ? null : AppColors.softCardShadow),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurfaceMuted : bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
                Text(
                  count,
                  style: AppTypography.statistic(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: AppTypography.cardTitle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary,
              ),
            ),
            Text(
              subtitle,
              style: AppTypography.secondary(
                fontSize: 11,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTabs(
    ActivityState state,
    ActivityNotifier notifier,
    bool isDark,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: ActivityCategory.values.map((cat) {
          final isSelected = state.selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => notifier.setCategory(cat),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppColors.sunsetCtaGradient : null,
                  color: isSelected
                      ? null
                      : (isDark ? AppColors.darkCard : Colors.white),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? Colors.transparent
                        : (isDark ? AppColors.darkBorder : AppColors.border),
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.28),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : (isDark ? null : AppColors.softCardShadow),
                ),
                child: Row(
                  children: [
                    Icon(
                      cat.icon,
                      size: 15,
                      color: isSelected
                          ? Colors.white
                          : (isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textSecondary),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      cat.label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : (isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSearchAndFilters(
    ActivityState state,
    ActivityNotifier notifier,
    bool isDark,
  ) {
    return Column(
      children: [
        // Full width sleek search bar (strictly single line)
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.border,
            ),
            boxShadow: isDark ? null : AppColors.softCardShadow,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.search_rounded,
                size: 20,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: notifier.setSearchQuery,
                  maxLines: 1,
                  minLines: 1,
                  textAlignVertical: TextAlignVertical.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'Search activity...',
                    hintMaxLines: 1,
                    hintStyle: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? AppColors.darkTextMuted
                          : AppColors.textMuted,
                      overflow: TextOverflow.ellipsis,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (state.searchQuery.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    _searchController.clear();
                    notifier.setSearchQuery('');
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Actions Row: Sort Filter & Record Button
        Row(
          children: [
            GestureDetector(
              onTap: notifier.toggleSortOrder,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                  boxShadow: isDark ? null : AppColors.softCardShadow,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      state.sortNewestFirst
                          ? Icons.arrow_downward_rounded
                          : Icons.arrow_upward_rounded,
                      size: 15,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      state.sortNewestFirst ? 'Sort: Newest' : 'Sort: Oldest',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => _openRecordApplication(context),
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text(
                'Record Application',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDynamicContent(
    ActivityState state,
    ActivityNotifier notifier,
    bool isDark,
  ) {
    switch (state.selectedCategory) {
      case ActivityCategory.all:
        return _buildAllActivityView(state, notifier, isDark);
      case ActivityCategory.applications:
        return _buildApplicationsView(state, notifier, isDark);
      case ActivityCategory.teams:
        return _buildTeamsView(state, notifier, isDark);
      case ActivityCategory.invitations:
        return _buildInvitationsView(state, notifier, isDark);
      case ActivityCategory.deadlines:
        return _buildDeadlinesView(state, notifier, isDark);
    }
  }

  // --- 1. All Activity View ---
  Widget _buildAllActivityView(
    ActivityState state,
    ActivityNotifier notifier,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Approaching Deadlines Spotlight
        if (state.deadlines.isNotEmpty) ...[
          _buildSectionHeader(
            title: 'Approaching Deadlines',
            actionText: 'View all',
            onAction: () => notifier.setCategory(ActivityCategory.deadlines),
            isDark: isDark,
          ),
          const SizedBox(height: 10),
          ...state.deadlines.take(2).map((d) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildDeadlineCard(d, notifier, isDark),
          )),
          const SizedBox(height: 8),
        ],

        // Pending Invitations & Requests
        if (state.teamActivities.isNotEmpty) ...[
          _buildSectionHeader(
            title: 'Team Requests & Invites',
            actionText: 'View all',
            onAction: () => notifier.setCategory(ActivityCategory.teams),
            isDark: isDark,
          ),
          const SizedBox(height: 10),
          ...state.teamActivities.take(2).map((t) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildTeamActivityCard(t, notifier, isDark),
          )),
          const SizedBox(height: 8),
        ],

        // Recent Applications Tracked
        _buildSectionHeader(
          title: 'Tracked Applications',
          actionText: 'View all',
          onAction: () => notifier.setCategory(ActivityCategory.applications),
          isDark: isDark,
        ),
        const SizedBox(height: 10),
        ...state.applications.take(2).map((a) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildApplicationCard(a, isDark),
        )),
        const SizedBox(height: 8),

        // Timeline Feed
        _buildSectionHeader(
          title: 'Recent Activity Timeline',
          isDark: isDark,
        ),
        const SizedBox(height: 10),
        _buildTimelineList(state.filteredTimeline, isDark),
      ],
    );
  }

  // --- 2. Applications View ---
  Widget _buildApplicationsView(
    ActivityState state,
    ActivityNotifier notifier,
    bool isDark,
  ) {
    final apps = state.filteredApplications;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Status Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              'All',
              'Applied',
              'Under Review',
              'Shortlisted',
              'Accepted',
              'Rejected',
            ].map((s) {
              final isSel = state.statusFilter.toLowerCase() == s.toLowerCase();
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(s),
                  selected: isSel,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    fontSize: 11.5,
                    fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                    color: isSel ? Colors.white : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
                  ),
                  backgroundColor: isDark ? AppColors.darkCard : Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  onSelected: (val) {
                    notifier.setStatusFilter(val ? s : 'All');
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),

        if (apps.isEmpty)
          _buildEmptyState(
            title: 'No applications found',
            subtitle: 'Try adjusting your search or record a new external application.',
            icon: Icons.assignment_late_outlined,
            isDark: isDark,
            actionLabel: '+ Record Application',
            onAction: () => _openRecordApplication(context),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: apps.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _buildApplicationCard(apps[index], isDark);
            },
          ),
      ],
    );
  }

  // --- 3. Teams View ---
  Widget _buildTeamsView(
    ActivityState state,
    ActivityNotifier notifier,
    bool isDark,
  ) {
    final items = state.filteredTeamActivities;
    if (items.isEmpty) {
      return _buildEmptyState(
        title: 'No pending team requests',
        subtitle: 'You are all caught up! Explore student teams to collaborate.',
        icon: Icons.groups_outlined,
        isDark: isDark,
        actionLabel: 'Find Teams',
        onAction: () => context.push('/teams'),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return _buildTeamActivityCard(items[index], notifier, isDark);
      },
    );
  }

  // --- 4. Invitations View ---
  Widget _buildInvitationsView(
    ActivityState state,
    ActivityNotifier notifier,
    bool isDark,
  ) {
    final invitations = state.teamActivities
        .where((t) => t.type == TeamActivityType.invitationReceived)
        .toList();

    if (invitations.isEmpty) {
      return _buildEmptyState(
        title: 'No pending invitations',
        subtitle: 'When other students invite you to hackathon teams, they will appear here.',
        icon: Icons.mark_email_read_outlined,
        isDark: isDark,
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: invitations.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return _buildTeamActivityCard(invitations[index], notifier, isDark);
      },
    );
  }

  // --- 5. Deadlines View ---
  Widget _buildDeadlinesView(
    ActivityState state,
    ActivityNotifier notifier,
    bool isDark,
  ) {
    final deadlines = state.filteredDeadlines;
    if (deadlines.isEmpty) {
      return _buildEmptyState(
        title: 'No upcoming deadlines',
        subtitle: 'All application milestones and dates are cleared.',
        icon: Icons.event_available_outlined,
        isDark: isDark,
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: deadlines.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return _buildDeadlineCard(deadlines[index], notifier, isDark);
      },
    );
  }

  // --- Card Renderers ---

  Widget _buildApplicationCard(TrackedApplication app, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
        boxShadow: isDark ? null : AppColors.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: app.status.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Icon(
                    app.category == 'Hackathons'
                        ? Icons.code_rounded
                        : Icons.work_outline_rounded,
                    color: app.status.color,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.title,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${app.company}  •  ${app.category}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              // Status Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: app.status.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: app.status.color.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  app.status.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: app.status.color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Provider vs Student-Reported Tag & Last Updated
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: app.isVerifiedProvider
                      ? AppColors.pastelGreenBg
                      : (isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      app.isVerifiedProvider
                          ? Icons.verified_rounded
                          : Icons.edit_note_rounded,
                      size: 11,
                      color: app.isVerifiedProvider
                          ? const Color(0xFF16A34A)
                          : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      app.isVerifiedProvider ? 'Verified Status' : 'Student-Reported',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: app.isVerifiedProvider
                            ? const Color(0xFF16A34A)
                            : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Updated ${app.lastUpdatedDate}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),

          if (app.notes != null && app.notes!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCardSoft : AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '💡 Notes: ${app.notes}',
                style: TextStyle(
                  fontSize: 11.5,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],

          const SizedBox(height: 14),

          // Action Buttons: Update Status & View Details
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    side: BorderSide(
                      color: isDark ? AppColors.darkBorder : AppColors.border,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => _openStatusUpdate(context, app),
                  icon: const Icon(Icons.edit_outlined, size: 14, color: AppColors.primary),
                  label: const Text(
                    'Update Status',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? AppColors.darkSurfaceMuted : AppColors.pastelOrangeBg,
                    foregroundColor: AppColors.primary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    if (app.opportunityId.startsWith('opp-ext-') && app.applyUrl != null) {
                      // External link or dialog
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('External portal: ${app.applyUrl}'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    } else {
                      context.push('/opportunity/${app.opportunityId}');
                    }
                  },
                  icon: const Icon(Icons.arrow_outward_rounded, size: 14),
                  label: const Text(
                    'View Opportunity',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTeamActivityCard(
    TeamActivityItem item,
    ActivityNotifier notifier,
    bool isDark,
  ) {
    final isInvite = item.type == TeamActivityType.invitationReceived;
    final isPending = item.status == TeamActivityStatus.pending;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isPending && isInvite
              ? AppColors.primary.withValues(alpha: 0.4)
              : (isDark ? AppColors.darkBorder : AppColors.border),
          width: isPending && isInvite ? 1.5 : 1,
        ),
        boxShadow: isDark ? null : AppColors.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isInvite
                      ? AppColors.pastelOrangeBg
                      : AppColors.pastelGreenBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Icon(
                    isInvite
                        ? Icons.mail_outline_rounded
                        : Icons.group_add_rounded,
                    color: isInvite
                        ? AppColors.primary
                        : const Color(0xFF16A34A),
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.teamName,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Role: ${item.role}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      item.targetOpportunity,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              // Status Pill
              _buildTeamStatusPill(item.status),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item.description,
            style: TextStyle(
              fontSize: 12.5,
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),

          // If Pending Invitation: Accept / Decline buttons
          if (isInvite && isPending) ...[
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFDC2626),
                      side: const BorderSide(color: Color(0xFFFCA5A5)),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => notifier.declineInvitation(item.id),
                    child: const Text(
                      'Decline',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => notifier.acceptInvitation(item.id),
                    child: const Text(
                      'Accept Invite',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.date,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                  ),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () => context.push('/teams'),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.primary),
                  label: const Text(
                    'View Team',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTeamStatusPill(TeamActivityStatus status) {
    Color color;
    String label;
    switch (status) {
      case TeamActivityStatus.pending:
        color = const Color(0xFFF59E0B);
        label = 'Pending';
        break;
      case TeamActivityStatus.accepted:
        color = const Color(0xFF16A34A);
        label = 'Accepted';
        break;
      case TeamActivityStatus.declined:
        color = const Color(0xFFEF4444);
        label = 'Declined';
        break;
      case TeamActivityStatus.rejected:
        color = const Color(0xFFEF4444);
        label = 'Rejected';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }

  Widget _buildDeadlineCard(
    UpcomingDeadlineItem item,
    ActivityNotifier notifier,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: item.isApproaching
              ? AppColors.primary.withValues(alpha: 0.4)
              : (isDark ? AppColors.darkBorder : AppColors.border),
          width: item.isApproaching ? 1.4 : 1,
        ),
        boxShadow: isDark ? null : AppColors.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: item.isApproaching
                      ? AppColors.pastelOrangeBg
                      : (isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.alarm_rounded,
                  color: item.isApproaching ? AppColors.primary : Colors.grey,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.organizer}  •  ${item.type}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              // Days remaining badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: item.isApproaching
                      ? const Color(0xFFEF4444).withValues(alpha: 0.12)
                      : (isDark ? AppColors.darkSurfaceMuted : AppColors.pastelBlueBg),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  item.daysRemaining <= 0
                      ? 'Due Today'
                      : '${item.daysRemaining}d left',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: item.isApproaching
                        ? const Color(0xFFEF4444)
                        : const Color(0xFF0284C7),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.calendar_month_rounded,
                    size: 13,
                    color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    item.dueDateFormatted,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              // Reminder Toggle button
              GestureDetector(
                onTap: () => notifier.toggleDeadlineReminder(item.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: item.isReminderSet
                        ? AppColors.pastelGreenBg
                        : (isDark ? AppColors.darkCardSoft : AppColors.surfaceMuted),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item.isReminderSet
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_off_outlined,
                        size: 12,
                        color: item.isReminderSet
                            ? const Color(0xFF16A34A)
                            : Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.isReminderSet ? 'Reminder ON' : 'Set Alert',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: item.isReminderSet
                              ? const Color(0xFF16A34A)
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineList(List<TimelineEvent> events, bool isDark) {
    if (events.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            'No recent activity recorded.',
            style: TextStyle(
              fontSize: 12.5,
              color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: events.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final ev = events[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.border,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurfaceMuted : ev.iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(ev.icon, size: 16, color: ev.iconColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            ev.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          ev.timeAgo,
                          style: TextStyle(
                            fontSize: 10.5,
                            color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ev.description,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader({
    required String title,
    String? actionText,
    VoidCallback? onAction,
    required bool isDark,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        if (actionText != null && onAction != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              actionText,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isDark,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurfaceMuted : AppColors.pastelOrangeBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 28, color: AppColors.primary),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: onAction,
              child: Text(
                actionLabel,
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
