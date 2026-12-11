import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/cc_badge.dart';
import '../../../core/widgets/cc_button.dart';
import '../models/opportunity.dart';
import '../providers/opportunity_provider.dart';
import '../../applications/providers/application_provider.dart';

class OpportunityDetailsScreen extends ConsumerWidget {
  final String opportunityId;

  const OpportunityDetailsScreen({
    super.key,
    required this.opportunityId,
  });

  void _shareOpportunity(Opportunity opp) {
    final link = opp.applyUrl.isNotEmpty ? opp.applyUrl : opp.officialSource;
    final prizeOrStipend = (opp.prize != null && opp.prize!.isNotEmpty)
        ? opp.prize!
        : (opp.stipend ?? 'Valuable Certificate & Experience');

    final shareText = '''🌟 Check out this opportunity on CampusConnect AI!

📌 ${opp.title}
🏢 Organizer: ${opp.organizer} (${opp.organizerType})
📅 Deadline: ${opp.deadline}
📍 Mode: ${opp.mode} • ${opp.location}
🏆 Prize/Stipend: $prizeOrStipend
🛠️ Skills: ${opp.requiredSkills.join(', ')}

👉 Click the link to view details & apply:
$link''';

    Share.share(
      shareText,
      subject: 'Opportunity: ${opp.title} on CampusConnect AI',
    );
  }

  Widget _buildInfoTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    Color iconColor = AppColors.primary,
    Color bgColor = AppColors.lavender,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: context.isDark ? AppColors.darkCardSoft : bgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 16),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: context.textPrimaryColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: context.textSecondaryColor,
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
    final opp = oppState.allOpportunities.firstWhere(
      (o) => o.id == opportunityId,
      orElse: () => oppState.allOpportunities.first,
    );

    final appState = ref.watch(applicationProvider);
    final hasApplied =
        appState.applications.any((a) => a.opportunityId == opp.id);

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.bg,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: context.textPrimaryColor),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.share_rounded, size: 20, color: context.textPrimaryColor),
            tooltip: 'Share Opportunity',
            onPressed: () => _shareOpportunity(opp),
          ),
          IconButton(
            icon: Icon(
              opp.isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: opp.isSaved ? AppColors.primary : context.textPrimaryColor,
            ),
            onPressed: () {
              ref.read(opportunityProvider.notifier).toggleSave(opp.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(opp.isSaved ? 'Removed from saved' : 'Saved opportunity!'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Visual Header Banner
                    Container(
                      width: double.infinity,
                      height: 160,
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
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -10,
                            bottom: -20,
                            child: Icon(
                              Icons.lightbulb_rounded,
                              size: 150,
                              color: Colors.white.withOpacity(0.12),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    opp.type.label.toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  opp.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Title
                    Text(
                      opp.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.4,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Badges row: [Hackathon] [Verified]
                    Row(
                      children: [
                        CCCategoryBadge(type: opp.type, fontSize: 11),
                        const SizedBox(width: 8),
                        if (opp.isVerified) const CCVerifiedBadge(),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // Organizer Card
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: context.cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: context.borderColor, width: 1),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: context.isDark ? AppColors.darkCardSoft : AppColors.lavender,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.apartment_rounded,
                                color: AppColors.primary,
                                size: 24,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  opp.organizer,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: context.textPrimaryColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  opp.organizerType,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: context.textSecondaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 4 Grid Tiles: Dates, Mode, Team Size, Prize Pool
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoTile(
                            context: context,
                            icon: Icons.calendar_today_rounded,
                            title: opp.dateRange,
                            subtitle: '(Deadline: ${opp.deadline})',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildInfoTile(
                            context: context,
                            icon: Icons.wifi_rounded,
                            title: opp.mode,
                            subtitle: 'Event Mode',
                            iconColor: AppColors.infoBlue,
                            bgColor: AppColors.infoBlueLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoTile(
                            context: context,
                            icon: Icons.groups_rounded,
                            title: opp.teamSize,
                            subtitle: 'Team Size',
                            iconColor: AppColors.catEvent,
                            bgColor: AppColors.catEventBg,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildInfoTile(
                            context: context,
                            icon: Icons.emoji_events_rounded,
                            title: opp.prize ?? 'Certificates',
                            subtitle: 'Prize Pool',
                            iconColor: AppColors.catScholarship,
                            bgColor: AppColors.catScholarshipBg,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Required Skills Section
                    Text(
                      'Required Skills',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: opp.requiredSkills.map((skill) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: context.isDark ? AppColors.darkCard : AppColors.lavender,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: context.isDark ? AppColors.darkBorder : AppColors.lavenderBorder,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            skill,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 20),

                    // About Section
                    Text(
                      'About',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      opp.about,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.5,
                        color: context.textSecondaryColor,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Eligibility
                    Text(
                      'Eligibility',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimaryColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      opp.eligibility,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.5,
                        color: context.textSecondaryColor,
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // Sticky Bottom Actions: "Apply Now" & "Visit Official Source"
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: context.cardBg,
                border: Border(top: BorderSide(color: context.borderColor, width: 1)),
                boxShadow: context.isDark ? null : const [
                  BoxShadow(
                    color: Color(0x0A101D54),
                    blurRadius: 16,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CCButton(
                    text: opp.isExpired
                        ? 'Deadline Passed'
                        : (hasApplied ? 'Application Submitted ✓' : 'Apply Now'),
                    width: double.infinity,
                    variant: opp.isExpired ? CCButtonVariant.secondary : CCButtonVariant.primary,
                    onPressed: opp.isExpired || hasApplied
                        ? null
                        : () {
                            ref
                                .read(applicationProvider.notifier)
                                .applyToOpportunity(opp);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Opening official application: ${opp.applyUrl} (Tracked in My Applications)'),
                                backgroundColor: AppColors.primary,
                              ),
                            );
                          },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: CCButton(
                          text: 'Official Source',
                          variant: CCButtonVariant.outline,
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Opening source: ${opp.officialSource}'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: CCButton(
                          text: 'Share',
                          variant: CCButtonVariant.outline,
                          onPressed: () => _shareOpportunity(opp),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
