import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../theme/app_typography.dart';
import '../../features/opportunities/models/opportunity.dart';
import '../../features/applications/models/application.dart';

class CCCategoryBadge extends StatelessWidget {
  final OpportunityType type;
  final double fontSize;
  final EdgeInsetsGeometry padding;

  const CCCategoryBadge({
    super.key,
    required this.type,
    this.fontSize = 11,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;

    switch (type) {
      case OpportunityType.hackathon:
        bg = AppColors.pastelOrangeBg;
        fg = AppColors.primary;
        break;
      case OpportunityType.internship:
        bg = AppColors.tagBlueBg;
        fg = AppColors.tagBlueText;
        break;
      case OpportunityType.workshop:
        bg = AppColors.tagMintBg;
        fg = AppColors.tagMintText;
        break;
      case OpportunityType.scholarship:
        bg = AppColors.tagAmberBg;
        fg = AppColors.tagAmberText;
        break;
      case OpportunityType.competition:
        bg = AppColors.coral.withValues(alpha: 0.15);
        fg = AppColors.coral;
        break;
      case OpportunityType.event:
        bg = AppColors.tagPinkBg;
        fg = AppColors.tagPinkText;
        break;
    }

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        type.label,
        style: AppTypography.secondary(
          color: fg,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class CCVerifiedBadge extends StatelessWidget {
  const CCVerifiedBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.tagMintBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.verified_rounded,
            color: AppColors.tagMintText,
            size: 13,
          ),
          const SizedBox(width: 4),
          Text(
            'Verified',
            style: AppTypography.secondary(
              color: AppColors.tagMintText,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class CCStatusBadge extends StatelessWidget {
  final ApplicationStatus status;

  const CCStatusBadge({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;

    switch (status) {
      case ApplicationStatus.applied:
        bg = AppColors.tagMintBg;
        fg = AppColors.tagMintText;
        break;
      case ApplicationStatus.interview:
        bg = AppColors.tagAmberBg;
        fg = AppColors.tagAmberText;
        break;
      case ApplicationStatus.offer:
        bg = const Color(0xFFDCFCE7);
        fg = const Color(0xFF15803D);
        break;
      case ApplicationStatus.rejected:
        bg = AppColors.tagPinkBg;
        fg = AppColors.tagPinkText;
        break;
      case ApplicationStatus.assessment:
        bg = AppColors.tagBlueBg;
        fg = AppColors.tagBlueText;
        break;
      case ApplicationStatus.saved:
      case ApplicationStatus.planning:
      case ApplicationStatus.withdrawn:
        bg = const Color(0xFFF1F2F6);
        fg = AppColors.textSecondary;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        status.label,
        style: AppTypography.highlight(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
