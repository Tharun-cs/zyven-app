import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../opportunities/models/opportunity.dart';
import '../../opportunities/providers/opportunity_provider.dart';

class OpportunityManagementScreen extends ConsumerStatefulWidget {
  const OpportunityManagementScreen({super.key});

  @override
  ConsumerState<OpportunityManagementScreen> createState() => _OpportunityManagementScreenState();
}

class _OpportunityManagementScreenState extends ConsumerState<OpportunityManagementScreen> {
  String _selectedFilter = 'all'; // all, approved, pending, draft, archived
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildBrandLogo(Opportunity opp) {
    IconData icon = Icons.business_center_rounded;
    Color color = AppColors.primary;
    Color bg = AppColors.lavender;

    switch (opp.type) {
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

    if (opp.iconCode == 'google') {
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

  Widget _buildFilterChip(String key, String label, IconData icon) {
    final isSelected = _selectedFilter == key;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => _selectedFilter = key),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary
                : (isDark ? AppColors.darkCardSoft : AppColors.cardSoft),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isSelected
                  ? AppColors.primary
                  : (isDark ? AppColors.darkBorder : AppColors.border),
              width: isSelected ? 1.4 : 1.0,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: isSelected
                    ? Colors.white
                    : (isDark ? AppColors.darkTextSecondary : AppColors.primary),
              ),
              const SizedBox(width: 6),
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final oppState = ref.watch(opportunityProvider);
    final oppNotifier = ref.read(opportunityProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Filter opportunities
    final filtered = oppState.allOpportunities.where((opp) {
      if (_selectedFilter == 'approved' && opp.reviewStatus != 'approved') return false;
      if (_selectedFilter == 'pending' && opp.reviewStatus != 'pending') return false;
      if (_selectedFilter == 'draft' && opp.reviewStatus != 'draft') return false;
      if (_selectedFilter == 'archived' && opp.reviewStatus != 'archived') return false;

      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchTitle = opp.title.toLowerCase().contains(q);
        final matchOrg = opp.organizer.toLowerCase().contains(q);
        final matchType = opp.type.label.toLowerCase().contains(q);
        return matchTitle || matchOrg || matchType;
      }
      return true;
    }).toList();

    final counts = {
      'all': oppState.allOpportunities.length,
      'approved': oppState.allOpportunities.where((o) => o.reviewStatus == 'approved').length,
      'pending': oppState.allOpportunities.where((o) => o.reviewStatus == 'pending').length,
      'draft': oppState.allOpportunities.where((o) => o.reviewStatus == 'draft').length,
      'archived': oppState.allOpportunities.where((o) => o.reviewStatus == 'archived').length,
    };

    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 16, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'Manage Opportunities',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: context.textPrimaryColor,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.pastelOrangeBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${oppState.allOpportunities.length}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.history_toggle_off_rounded,
                          color: context.textSecondaryColor,
                          size: 22,
                        ),
                        tooltip: 'Expired Opportunities',
                        onPressed: () => context.push('/admin/opportunities/expired'),
                      ),
                      IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                            gradient: AppColors.sunsetCtaGradient,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                        ),
                        tooltip: 'Add Opportunity',
                        onPressed: () => context.push('/admin/opportunities/add'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Search Field (Student Explore Style)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(20),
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
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val.trim()),
                  style: TextStyle(color: context.textPrimaryColor, fontSize: 13.5),
                  decoration: InputDecoration(
                    hintText: 'Search title, company, hackathon, role...',
                    hintStyle: TextStyle(color: context.textMutedColor, fontSize: 13),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary, size: 20),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.close_rounded, color: context.textMutedColor, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  ),
                ),
              ),
            ),

            // Filter Chips Row
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(
                children: [
                  _buildFilterChip('all', 'All (${counts['all']})', Icons.apps_rounded),
                  _buildFilterChip('approved', 'Published (${counts['approved']})', Icons.check_circle_outline_rounded),
                  _buildFilterChip('pending', 'Pending (${counts['pending']})', Icons.hourglass_top_rounded),
                  _buildFilterChip('draft', 'Drafts (${counts['draft']})', Icons.edit_note_rounded),
                  _buildFilterChip('archived', 'Archived (${counts['archived']})', Icons.inventory_2_outlined),
                ],
              ),
            ),

            // Count summary bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Showing ${filtered.length} listings',
                    style: TextStyle(
                      fontSize: 12,
                      color: context.textSecondaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.push('/admin/opportunities/expired'),
                    child: Row(
                      children: const [
                        Icon(Icons.event_busy_rounded, size: 13, color: AppColors.primary),
                        SizedBox(width: 4),
                        Text(
                          'View Expired',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Opportunity List (Matching ExploreOpportunityCard)
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.inventory_2_outlined,
                              color: context.textMutedColor,
                              size: 32,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'No opportunities found',
                            style: TextStyle(
                              color: context.textPrimaryColor,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Try clearing search or change active filter.',
                            style: TextStyle(
                              color: context.textSecondaryColor,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 95),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final opp = filtered[index];
                        return _buildOpportunityAdminCard(opp, oppNotifier, isDark);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOpportunityAdminCard(Opportunity opp, OpportunityNotifier oppNotifier, bool isDark) {
    Color statusColor;
    Color statusBg;
    String statusText;
    switch (opp.reviewStatus) {
      case 'approved':
        statusColor = const Color(0xFF16A34A);
        statusBg = AppColors.pastelGreenBg;
        statusText = 'Published';
        break;
      case 'pending':
        statusColor = const Color(0xFFD97706);
        statusBg = const Color(0xFFFEF3C7);
        statusText = 'Pending Approval';
        break;
      case 'draft':
        statusColor = const Color(0xFF2563EB);
        statusBg = AppColors.pastelBlueBg;
        statusText = 'Draft / Unpub';
        break;
      case 'archived':
        statusColor = context.textSecondaryColor;
        statusBg = isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted;
        statusText = 'Archived';
        break;
      case 'rejected':
        statusColor = const Color(0xFFDC2626);
        statusBg = AppColors.pastelPinkBg;
        statusText = 'Rejected';
        break;
      default:
        statusColor = context.textSecondaryColor;
        statusBg = isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted;
        statusText = opp.reviewStatus.toUpperCase();
    }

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
                  color: AppColors.primary.withValues(alpha: 0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/admin/opportunities/details/${opp.id}'),
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Brand Logo, Type & Status Pill
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBrandLogo(opp),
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
                                  color: statusBg,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      statusText,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: statusColor,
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
                              fontSize: 15.5,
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

                const SizedBox(height: 10),

                // Deadline & Prize
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 13, color: context.textSecondaryColor),
                    const SizedBox(width: 4),
                    Text(
                      'Deadline: ${opp.deadline}',
                      style: TextStyle(fontSize: 11.5, color: context.textSecondaryColor),
                    ),
                    const Spacer(),
                    if (opp.prize != null && opp.prize!.isNotEmpty)
                      Text(
                        opp.prize!,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 12),
                Divider(color: isDark ? AppColors.darkBorder : AppColors.border, height: 1),
                const SizedBox(height: 8),

                // Action Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Edit button
                    GestureDetector(
                      onTap: () => context.push('/admin/opportunities/edit/${opp.id}'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.edit_outlined, size: 13, color: context.textPrimaryColor),
                            const SizedBox(width: 4),
                            Text(
                              'Edit',
                              style: TextStyle(
                                color: context.textPrimaryColor,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Publish / Unpublish Toggle
                    if (opp.reviewStatus == 'approved')
                      GestureDetector(
                        onTap: () {
                          oppNotifier.unpublishOpportunity(opp.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Opportunity moved to Draft / Unpublished'),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.visibility_off_outlined, size: 13, color: Color(0xFFD97706)),
                              SizedBox(width: 4),
                              Text(
                                'Unpublish',
                                style: TextStyle(
                                  color: Color(0xFFD97706),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      GestureDetector(
                        onTap: () {
                          oppNotifier.publishOpportunity(opp.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Opportunity published successfully! ✨'),
                              backgroundColor: AppColors.primary,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.pastelGreenBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.publish_rounded, size: 13, color: Color(0xFF16A34A)),
                              SizedBox(width: 4),
                              Text(
                                'Publish',
                                style: TextStyle(
                                  color: Color(0xFF16A34A),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    const SizedBox(width: 8),

                    // More Menu (Archive, Delete)
                    PopupMenuButton<String>(
                      icon: Icon(Icons.more_vert_rounded, color: context.textSecondaryColor, size: 18),
                      color: isDark ? AppColors.darkCard : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
                      ),
                      onSelected: (value) {
                        if (value == 'archive') {
                          oppNotifier.archiveOpportunity(opp.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Opportunity moved to archive.'),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        } else if (value == 'delete') {
                          _confirmDelete(context, opp, oppNotifier, isDark);
                        }
                      },
                      itemBuilder: (ctx) => [
                        PopupMenuItem(
                          value: 'archive',
                          child: Row(
                            children: [
                              Icon(Icons.archive_outlined, size: 16, color: context.textPrimaryColor),
                              const SizedBox(width: 8),
                              Text('Archive', style: TextStyle(color: context.textPrimaryColor, fontSize: 13)),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline_rounded, size: 16, color: Color(0xFFDC2626)),
                              SizedBox(width: 8),
                              Text('Delete', style: TextStyle(color: Color(0xFFDC2626), fontSize: 13)),
                            ],
                          ),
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

  void _confirmDelete(BuildContext context, Opportunity opp, OpportunityNotifier oppNotifier, bool isDark) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkCard : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
        ),
        title: Text(
          'Delete Opportunity?',
          style: TextStyle(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Text(
          'Are you sure you want to permanently delete "${opp.title}"? This action cannot be undone.',
          style: TextStyle(
            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            fontSize: 13,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              oppNotifier.deleteOpportunity(opp.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Opportunity deleted permanently'),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
