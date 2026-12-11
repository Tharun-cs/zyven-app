import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/cc_badge.dart';
import '../models/application.dart';
import '../providers/application_provider.dart';

class MyApplicationsScreen extends ConsumerWidget {
  const MyApplicationsScreen({super.key});

  Widget _buildFilterTab({
    required BuildContext context,
    required ApplicationFilterTab tab,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : (context.isDark ? AppColors.darkCard : Colors.white),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? AppColors.primary : context.borderColor,
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : (context.isDark ? null : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]),
        ),
        child: Text(
          label,
          style: AppTypography.navLabel(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? Colors.white : (context.isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
          ),
        ),
      ),
    );
  }

  Widget _buildApplicationCard({
    required BuildContext context,
    required Application application,
    required VoidCallback onTap,
  }) {
    Widget leadingWidget;
    if (application.iconCode == 'google') {
      leadingWidget = Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFFE5F3FE),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Text(
            'G',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 22,
              color: Color(0xFF4285F4),
            ),
          ),
        ),
      );
    } else if (application.iconCode == 'microsoft') {
      leadingWidget = Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Icon(Icons.window_rounded, color: Color(0xFFF59E0B), size: 24),
        ),
      );
    } else if (application.iconCode == 'technova') {
      leadingWidget = Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFFFFE7F1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Icon(Icons.hub_rounded, color: Color(0xFFE84393), size: 24),
        ),
      );
    } else {
      leadingWidget = Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFFDCFCE7),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Icon(Icons.event_note_rounded, color: Color(0xFF00B894), size: 24),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(24),
        boxShadow: context.isDark ? null : AppColors.softCardShadow,
        border: Border.all(color: context.borderColor, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                leadingWidget,
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        application.title,
                        style: AppTypography.cardTitle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimaryColor,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        application.organizer,
                        style: AppTypography.secondary(
                          fontSize: 12.5,
                          color: context.textSecondaryColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          CCStatusBadge(status: application.status),
                          const SizedBox(width: 10),
                          Text(
                            application.appliedDate,
                            style: AppTypography.caption(
                              fontSize: 11.5,
                              color: context.textMutedColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: context.isDark ? AppColors.darkCardSoft : AppColors.cardSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: context.textSecondaryColor,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showStatusUpdateSheet(BuildContext context, WidgetRef ref, Application app) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: context.isDark ? AppColors.darkBorder : AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Update: ${app.title}',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: context.textPrimaryColor,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Track your application progress and milestones',
                style: TextStyle(fontSize: 13, color: context.textSecondaryColor),
              ),
              const SizedBox(height: 16),
              ...[
                ApplicationStatus.applied,
                ApplicationStatus.interview,
                ApplicationStatus.offer,
                ApplicationStatus.withdrawn,
              ].map((status) {
                final isCurrent = app.status == status;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    status.label,
                    style: TextStyle(
                      fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                      color: isCurrent ? context.textPrimaryColor : context.textSecondaryColor,
                    ),
                  ),
                  leading: CCStatusBadge(status: status),
                  trailing: isCurrent
                      ? const Icon(Icons.check_circle_rounded, color: AppColors.primary)
                      : null,
                  onTap: () {
                    ref.read(applicationProvider.notifier).updateStatus(app.id, status);
                    Navigator.pop(ctx);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final applicationState = ref.watch(applicationProvider);
    final currentFilter = applicationState.currentTab;
    final applications = applicationState.filteredApplications;

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: context.bg,
        elevation: 0,
        title: Text(
          'My Applications',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: context.textPrimaryColor,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: context.isDark ? AppColors.darkCard : AppColors.pastelOrangeBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.trending_up_rounded, color: AppColors.primary, size: 16),
                const SizedBox(width: 4),
                Text(
                  '${applications.length} active',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filter Pills Bar matching ZenZ
            Container(
              height: 48,
              margin: const EdgeInsets.fromLTRB(0, 8, 0, 12),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _buildFilterTab(
                    context: context,
                    tab: ApplicationFilterTab.all,
                    label: 'All (${applicationState.applications.length})',
                    isSelected: currentFilter == ApplicationFilterTab.all,
                    onTap: () => ref.read(applicationProvider.notifier).setTab(ApplicationFilterTab.all),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterTab(
                    context: context,
                    tab: ApplicationFilterTab.applied,
                    label: 'Applied',
                    isSelected: currentFilter == ApplicationFilterTab.applied,
                    onTap: () => ref.read(applicationProvider.notifier).setTab(ApplicationFilterTab.applied),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterTab(
                    context: context,
                    tab: ApplicationFilterTab.interview,
                    label: 'Interview',
                    isSelected: currentFilter == ApplicationFilterTab.interview,
                    onTap: () => ref.read(applicationProvider.notifier).setTab(ApplicationFilterTab.interview),
                  ),
                  const SizedBox(width: 8),
                  _buildFilterTab(
                    context: context,
                    tab: ApplicationFilterTab.offer,
                    label: 'Offer',
                    isSelected: currentFilter == ApplicationFilterTab.offer,
                    onTap: () => ref.read(applicationProvider.notifier).setTab(ApplicationFilterTab.offer),
                  ),
                ],
              ),
            ),

            // Applications List
            Expanded(
              child: applications.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: const BoxDecoration(
                              color: AppColors.pastelOrangeBg,
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.inbox_rounded,
                                color: AppColors.primary,
                                size: 32,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'No applications found',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Explore opportunities to submit your first application',
                            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 100),
                      itemCount: applications.length,
                      itemBuilder: (context, index) {
                        final app = applications[index];
                        return _buildApplicationCard(
                          context: context,
                          application: app,
                          onTap: () => _showStatusUpdateSheet(context, ref, app),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
