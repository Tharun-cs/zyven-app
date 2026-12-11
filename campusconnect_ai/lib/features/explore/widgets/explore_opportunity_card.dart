import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../auth/providers/auth_provider.dart';
import '../../opportunities/models/opportunity.dart';
import '../../opportunities/providers/opportunity_provider.dart';

class ExploreOpportunityCard extends ConsumerWidget {
  final Opportunity opportunity;
  final VoidCallback onTap;

  const ExploreOpportunityCard({
    super.key,
    required this.opportunity,
    required this.onTap,
  });

  Widget _buildBrandLogo(BuildContext context) {
    IconData icon = Icons.business_center_rounded;
    Color color = AppColors.primary;
    Color bg = AppColors.lavender;

    switch (opportunity.type) {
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

    if (opportunity.iconCode == 'google') {
      return Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Center(
          child: Text(
            'G',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Color(0xFF4285F4),
            ),
          ),
        ),
      );
    }

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userSkills = ref.watch(authProvider).user.skills.map((s) => s.toLowerCase()).toSet();

    // Calendar days remaining till deadline
    int? daysLeft;
    if (opportunity.deadlineDate != null) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final target = DateTime(
        opportunity.deadlineDate!.year,
        opportunity.deadlineDate!.month,
        opportunity.deadlineDate!.day,
      );
      daysLeft = target.difference(today).inDays;
    }
    final isClosingSoon = daysLeft != null && daysLeft >= 0 && daysLeft <= 7;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Logo, Title & Organizer, Bookmark Action
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBrandLogo(context),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  opportunity.title,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                                    letterSpacing: -0.3,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  opportunity.organizer,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (opportunity.isVerified) ...[
                                const SizedBox(width: 5),
                                const Icon(
                                  Icons.verified_rounded,
                                  color: Color(0xFF00B894),
                                  size: 15,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Independent Bookmark Button
                    IconButton(
                      icon: Icon(
                        opportunity.isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: opportunity.isSaved
                            ? AppColors.primary
                            : (isDark ? AppColors.darkTextMuted : AppColors.textMuted),
                        size: 22,
                      ),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      onPressed: () {
                        ref.read(opportunityProvider.notifier).toggleSave(opportunity.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              opportunity.isSaved
                                  ? 'Removed from saved opportunities'
                                  : 'Saved to your bookmarks! View in Activity / Saved',
                            ),
                            duration: const Duration(seconds: 2),
                            backgroundColor: AppColors.primary,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Category Badge & Mode / Location Row
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurfaceMuted : AppColors.lavender,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        opportunity.type.label,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCardSoft : AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            opportunity.mode.toLowerCase().contains('online')
                                ? Icons.laptop_mac_rounded
                                : Icons.place_rounded,
                            size: 12,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 180),
                            child: Text(
                              '${opportunity.mode}${opportunity.city != null && opportunity.city != "Virtual" ? " • ${opportunity.city}" : ""}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (opportunity.participationFee.toLowerCase().contains('free'))
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF143026) : const Color(0xFFE6F9F0),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Free',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF00B894),
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 10),

                // Short Description
                Text(
                  opportunity.about,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 12),

                // Required Skills Tag Row (Matching Skills Highlighted)
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: opportunity.requiredSkills.take(4).map((skill) {
                    final isUserSkill = userSkills.contains(skill.toLowerCase());
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isUserSkill
                            ? (isDark ? AppColors.darkSurfaceMuted : AppColors.pastelPurpleBg)
                            : (isDark ? AppColors.darkCardSoft : AppColors.cardSoft),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isUserSkill
                              ? AppColors.primary.withValues(alpha: 0.5)
                              : (isDark ? AppColors.darkBorder : AppColors.border),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isUserSkill) ...[
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 11,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 3),
                          ],
                          Text(
                            skill,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isUserSkill ? FontWeight.w800 : FontWeight.w600,
                              color: isUserSkill
                                  ? AppColors.primary
                                  : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 14),
                Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.divider),
                const SizedBox(height: 12),

                // Bottom Meta Row: Stipend/Prize, Deadline, View Details
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          // Financial reward / Prize / Stipend
                          if (opportunity.stipend != null || opportunity.prize != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  opportunity.stipend != null
                                      ? Icons.monetization_on_outlined
                                      : Icons.emoji_events_outlined,
                                  size: 14,
                                  color: AppColors.pastelOrangeText,
                                ),
                                const SizedBox(width: 4),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 110),
                                  child: Text(
                                    opportunity.stipend ?? opportunity.prize!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.pastelOrangeText,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                          // Deadline info
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 13,
                                color: isClosingSoon ? AppColors.error : (isDark ? AppColors.darkTextMuted : AppColors.textMuted),
                              ),
                              const SizedBox(width: 4),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 115),
                                child: Text(
                                  isClosingSoon
                                      ? (daysLeft == 0 ? 'Closing today' : 'Closing in $daysLeft d')
                                      : 'Due ${opportunity.deadline}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isClosingSoon ? FontWeight.w800 : FontWeight.w600,
                                    color: isClosingSoon
                                        ? AppColors.error
                                        : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),

                    // "View Details" action
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View Details',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                        SizedBox(width: 3),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 10,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
