import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../opportunities/models/opportunity.dart';

class CategoryCard extends StatelessWidget {
  final OpportunityType type;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.type,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color iconColor;
    IconData icon;
    String label;

    switch (type) {
      case OpportunityType.hackathon:
        bg = AppColors.catHackathonBg;
        iconColor = AppColors.catHackathon;
        icon = Icons.terminal_rounded;
        label = 'Hackathons';
        break;
      case OpportunityType.internship:
        bg = AppColors.catInternshipBg;
        iconColor = AppColors.catInternship;
        icon = Icons.business_center_rounded;
        label = 'Internships';
        break;
      case OpportunityType.workshop:
        bg = AppColors.pastelGreenBg;
        iconColor = AppColors.pastelGreenText;
        icon = Icons.psychology_rounded;
        label = 'Workshops';
        break;
      case OpportunityType.scholarship:
        bg = AppColors.catScholarshipBg;
        iconColor = AppColors.catScholarship;
        icon = Icons.school_rounded;
        label = 'Scholarships';
        break;
      case OpportunityType.competition:
        bg = AppColors.coral.withValues(alpha: 0.15);
        iconColor = AppColors.coral;
        icon = Icons.emoji_events_rounded;
        label = 'Competitions';
        break;
      case OpportunityType.event:
        bg = AppColors.catEventBg;
        iconColor = AppColors.catEvent;
        icon = Icons.event_available_rounded;
        label = 'College Events';
        break;
    }

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? iconColor : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: iconColor.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: iconColor, size: 16),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: iconColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
