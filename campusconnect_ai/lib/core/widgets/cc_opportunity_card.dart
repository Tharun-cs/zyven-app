import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../animations/cc_animations.dart';
import '../theme/app_typography.dart';
import '../../features/opportunities/models/opportunity.dart';
import 'cc_badge.dart';

class CCOpportunityCard extends StatelessWidget {
  final Opportunity opportunity;
  final VoidCallback onTap;
  final VoidCallback? onBookmarkTap;
  final bool compact;

  const CCOpportunityCard({
    super.key,
    required this.opportunity,
    required this.onTap,
    this.onBookmarkTap,
    this.compact = false,
  });

  Widget _buildLeadingIcon() {
    IconData iconData;
    Color iconColor;
    Color bgColor;

    switch (opportunity.type) {
      case OpportunityType.hackathon:
        iconData = Icons.code_rounded;
        iconColor = AppColors.catHackathon;
        bgColor = AppColors.catHackathonBg;
        break;
      case OpportunityType.internship:
        iconData = Icons.business_center_rounded;
        iconColor = AppColors.catInternship;
        bgColor = AppColors.catInternshipBg;
        break;
      case OpportunityType.workshop:
        iconData = Icons.psychology_rounded;
        iconColor = AppColors.pastelGreenText;
        bgColor = AppColors.pastelGreenBg;
        break;
      case OpportunityType.scholarship:
        iconData = Icons.school_rounded;
        iconColor = AppColors.catScholarship;
        bgColor = AppColors.catScholarshipBg;
        break;
      case OpportunityType.competition:
        iconData = Icons.emoji_events_rounded;
        iconColor = AppColors.coral;
        bgColor = AppColors.coral.withValues(alpha: 0.15);
        break;
      case OpportunityType.event:
        iconData = Icons.event_available_rounded;
        iconColor = AppColors.catEvent;
        bgColor = AppColors.catEventBg;
        break;
    }

    // Special brand icons if specified
    if (opportunity.iconCode == 'gdsc') {
      return Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Text(
            '</>',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: Color(0xFFEA4335),
            ),
          ),
        ),
      );
    } else if (opportunity.iconCode == 'google') {
      return Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFF6F9FE),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Text(
            'G',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 20,
              color: Color(0xFF4285F4),
            ),
          ),
        ),
      );
    }

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Icon(
          iconData,
          color: iconColor,
          size: 22,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CCPressScale(
      onTap: onTap,
      scaleDown: 0.97,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.borderColor, width: 1),
          boxShadow: context.isDark ? null : [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              _buildLeadingIcon(),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      opportunity.title,
                      style: AppTypography.cardTitle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: context.textPrimaryColor,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        CCCategoryBadge(
                          type: opportunity.type,
                          fontSize: 10,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${opportunity.dateRange}  •  ${opportunity.mode}',
                            style: AppTypography.secondary(
                              fontSize: 11.5,
                              color: context.textSecondaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: context.textMutedColor,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
