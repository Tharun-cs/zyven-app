import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../opportunities/models/opportunity.dart';
import '../../opportunities/providers/opportunity_provider.dart';

class ExploreFilterSheet extends ConsumerWidget {
  const ExploreFilterSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const ExploreFilterSheet(),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, {String? subtitle}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              letterSpacing: -0.2,
            ),
          ),
          if (subtitle != null)
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : (isDark ? AppColors.darkCardSoft : AppColors.cardSoft),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : (isDark ? AppColors.darkBorder : AppColors.border),
            width: isSelected ? 1.5 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.28),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: isSelected ? Colors.white : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected
                    ? Colors.white
                    : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final oppState = ref.watch(opportunityProvider);
    final oppNotifier = ref.read(opportunityProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final matchingCount = oppState.filteredOpportunities.length;

    final sortOptions = [
      {'key': 'recommended', 'label': 'Recommended for You', 'icon': Icons.auto_awesome_rounded},
      {'key': 'latest', 'label': 'Latest Opportunities', 'icon': Icons.new_releases_outlined},
      {'key': 'deadline', 'label': 'Deadline Approaching', 'icon': Icons.hourglass_bottom_rounded},
      {'key': 'relevant', 'label': 'Most Relevant', 'icon': Icons.tune_rounded},
    ];

    final modeOptions = ['All', 'Online', 'Hybrid', 'On Campus'];
    final cityOptions = ['All', 'Virtual', 'Bengaluru', 'Delhi', 'Hyderabad', 'Remote'];
    final yearOptions = ['All', '1st Year', '2nd Year', '3rd Year', 'Final Year'];
    final popularSkills = [
      'Python',
      'Flutter',
      'React',
      'Machine Learning',
      'UI/UX',
      'System Design',
      'SQL',
      'Cloud',
      'Algorithms',
      'Git',
    ];

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 28,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 16, 12),
            child: Column(
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkBorder : AppColors.border,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Filter & Sort',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                        if (oppState.activeFiltersCount > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${oppState.activeFiltersCount}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    TextButton(
                      onPressed: oppNotifier.resetFilters,
                      child: const Text(
                        'Reset All',
                        style: TextStyle(
                          color: AppColors.coral,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Divider(height: 1, thickness: 1, color: isDark ? AppColors.darkDivider : AppColors.divider),

          // Scrollable Filter Sections
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Sort Options
                  _buildSectionTitle(context, 'Sort Opportunities By'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: sortOptions.map((opt) {
                      final isSelected = oppState.sortBy == opt['key'];
                      return _buildFilterChip(
                        context: context,
                        label: opt['label'] as String,
                        icon: opt['icon'] as IconData,
                        isSelected: isSelected,
                        onTap: () => oppNotifier.setSortBy(opt['key'] as String),
                      );
                    }).toList(),
                  ),

                  // 2. Opportunity Type
                  _buildSectionTitle(context, 'Opportunity Category'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildFilterChip(
                        context: context,
                        label: 'All Categories',
                        isSelected: oppState.selectedType == null,
                        onTap: () => oppNotifier.selectType(null),
                      ),
                      ...OpportunityType.values.map((type) {
                        final isSelected = oppState.selectedType == type;
                        return _buildFilterChip(
                          context: context,
                          label: type.label,
                          isSelected: isSelected,
                          onTap: () => oppNotifier.selectType(type),
                        );
                      }),
                    ],
                  ),

                  // 3. Participation Mode
                  _buildSectionTitle(context, 'Participation Mode'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: modeOptions.map((mode) {
                      final isSelected = (oppState.selectedMode ?? 'All') == mode;
                      return _buildFilterChip(
                        context: context,
                        label: mode,
                        isSelected: isSelected,
                        onTap: () => oppNotifier.selectMode(mode == 'All' ? null : mode),
                      );
                    }).toList(),
                  ),

                  // 4. Location / City
                  _buildSectionTitle(context, 'Location & City'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: cityOptions.map((city) {
                      final isSelected = (oppState.selectedCity ?? 'All') == city;
                      return _buildFilterChip(
                        context: context,
                        label: city,
                        icon: city == 'Virtual' ? Icons.laptop_mac_rounded : Icons.location_on_rounded,
                        isSelected: isSelected,
                        onTap: () => oppNotifier.selectCity(city == 'All' ? null : city),
                      );
                    }).toList(),
                  ),

                  // 5. Required Skills
                  _buildSectionTitle(context, 'Required Skills', subtitle: 'Select matching skills'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: popularSkills.map((skill) {
                      final isSelected = oppState.selectedSkills.contains(skill);
                      return _buildFilterChip(
                        context: context,
                        label: skill,
                        isSelected: isSelected,
                        onTap: () => oppNotifier.toggleSkillFilter(skill),
                      );
                    }).toList(),
                  ),

                  // 6. Student Eligibility / Academic Year
                  _buildSectionTitle(context, 'Eligibility & Academic Year'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: yearOptions.map((yr) {
                      final isSelected = (oppState.selectedYear ?? 'All') == yr;
                      return _buildFilterChip(
                        context: context,
                        label: yr,
                        isSelected: isSelected,
                        onTap: () => oppNotifier.selectYear(yr == 'All' ? null : yr),
                      );
                    }).toList(),
                  ),

                  // 7. Special Toggles
                  _buildSectionTitle(context, 'Additional Options'),
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCardSoft : AppColors.cardSoft,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isDark ? AppColors.darkBorder : AppColors.border,
                      ),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile.adaptive(
                          title: const Text(
                            'Free Participation Only',
                            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                          ),
                          subtitle: const Text(
                            'Excludes opportunities with application fees',
                            style: TextStyle(fontSize: 11.5),
                          ),
                          value: oppState.isFreeOnly,
                          activeColor: AppColors.primary,
                          onChanged: (_) => oppNotifier.toggleFreeOnly(),
                        ),
                        Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.divider),
                        SwitchListTile.adaptive(
                          title: const Text(
                            'Verified Listings Only',
                            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                          ),
                          subtitle: const Text(
                            'Only show officially verified organizers & companies',
                            style: TextStyle(fontSize: 11.5),
                          ),
                          value: oppState.verifiedOnly,
                          activeColor: const Color(0xFF00B894),
                          onChanged: (_) => oppNotifier.toggleVerifiedOnly(),
                        ),
                        Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.divider),
                        SwitchListTile.adaptive(
                          title: const Text(
                            'Has Stipend or Cash Prize',
                            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                          ),
                          subtitle: const Text(
                            'Show opportunities offering financial rewards or monthly stipend',
                            style: TextStyle(fontSize: 11.5),
                          ),
                          value: oppState.hasPrizeOrStipend,
                          activeColor: AppColors.primary,
                          onChanged: (_) => oppNotifier.togglePrizeOrStipend(),
                        ),
                      ],
                    ),
                  ),

                  // 8. Application Deadline
                  _buildSectionTitle(context, 'Application Deadline'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildFilterChip(
                        context: context,
                        label: 'All Deadlines',
                        isSelected: oppState.deadlineFilter == null || oppState.deadlineFilter == 'all',
                        onTap: () => oppNotifier.setDeadlineFilter('all'),
                      ),
                      _buildFilterChip(
                        context: context,
                        label: 'Closing Soon (< 10 Days)',
                        icon: Icons.timer_outlined,
                        isSelected: oppState.deadlineFilter == 'closing_soon',
                        onTap: () => oppNotifier.setDeadlineFilter('closing_soon'),
                      ),
                      _buildFilterChip(
                        context: context,
                        label: 'This Month',
                        icon: Icons.calendar_today_rounded,
                        isSelected: oppState.deadlineFilter == 'this_month',
                        onTap: () => oppNotifier.setDeadlineFilter('this_month'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Sticky Bottom Apply Button
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              border: Border(
                top: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.border,
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                      elevation: 0,
                    ),
                    child: Text(
                      'Apply Filters ($matchingCount ${matchingCount == 1 ? "Result" : "Results"})',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
