import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../models/admin_models.dart';
import '../providers/admin_provider.dart';

class ReportsModerationScreen extends ConsumerStatefulWidget {
  const ReportsModerationScreen({super.key});

  @override
  ConsumerState<ReportsModerationScreen> createState() => _ReportsModerationScreenState();
}

class _ReportsModerationScreenState extends ConsumerState<ReportsModerationScreen> {
  String _selectedStatus = 'pending'; // 'pending', 'resolved', 'dismissed', 'all'
  String _selectedType = 'all'; // 'all', 'opportunity', 'student', 'team'
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _resolutionController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    _resolutionController.dispose();
    super.dispose();
  }

  Widget _buildTargetIcon(ReportTargetType type) {
    IconData icon;
    Color color;
    Color bg;

    switch (type) {
      case ReportTargetType.opportunity:
        icon = Icons.layers_rounded;
        color = AppColors.primary;
        bg = AppColors.pastelOrangeBg;
        break;
      case ReportTargetType.student:
        icon = Icons.school_rounded;
        color = const Color(0xFF2563EB);
        bg = AppColors.pastelBlueBg;
        break;
      case ReportTargetType.team:
        icon = Icons.groups_rounded;
        color = const Color(0xFF7C3AED);
        bg = AppColors.pastelPurpleBg;
        break;
    }

    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 13,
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

  Widget _buildTargetTypePill({
    required String key,
    required String label,
  }) {
    final isSelected = _selectedType == key;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: () => setState(() => _selectedType = key),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? AppColors.darkSurfaceMuted : AppColors.pastelOrangeBg)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? AppColors.primary.withValues(alpha: 0.5)
                  : (isDark ? AppColors.darkBorder : AppColors.border.withValues(alpha: 0.7)),
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
              color: isSelected
                  ? AppColors.primary
                  : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(adminProvider);
    final adminNotifier = ref.read(adminProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pendingCount = adminState.reports.where((r) => r.status == ReportStatus.pending).length;
    final resolvedCount = adminState.reports.where((r) => r.status == ReportStatus.resolved).length;
    final dismissedCount = adminState.reports.where((r) => r.status == ReportStatus.dismissed).length;

    final filtered = adminState.reports.where((r) {
      if (_selectedStatus == 'pending' && r.status != ReportStatus.pending) return false;
      if (_selectedStatus == 'resolved' && r.status != ReportStatus.resolved) return false;
      if (_selectedStatus == 'dismissed' && r.status != ReportStatus.dismissed) return false;

      if (_selectedType == 'opportunity' && r.targetType != ReportTargetType.opportunity) return false;
      if (_selectedType == 'student' && r.targetType != ReportTargetType.student) return false;
      if (_selectedType == 'team' && r.targetType != ReportTargetType.team) return false;

      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchTitle = r.targetTitle.toLowerCase().contains(q);
        final matchReason = r.reason.toLowerCase().contains(q);
        final matchReporter = r.reportedBy.toLowerCase().contains(q);
        final matchDetails = r.details.toLowerCase().contains(q);
        if (!matchTitle && !matchReason && !matchReporter && !matchDetails) return false;
      }

      return true;
    }).toList();

    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'Reports & Moderation',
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
                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          '$pendingCount Pending',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Safety Center',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: context.textSecondaryColor,
                    ),
                  ),
                ],
              ),
            ),

            // Search Bar (Student Explore Style)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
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
                    hintText: 'Search by title, reason, or reporter...',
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
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ),
            ),

            // Primary Status Filter Chips (Pill shaped, horizontal scroll)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
              child: Row(
                children: [
                  _buildFilterChip(
                    label: 'Pending ($pendingCount)',
                    icon: Icons.hourglass_top_rounded,
                    isSelected: _selectedStatus == 'pending',
                    onTap: () => setState(() => _selectedStatus = 'pending'),
                  ),
                  _buildFilterChip(
                    label: 'Resolved ($resolvedCount)',
                    icon: Icons.check_circle_outline_rounded,
                    isSelected: _selectedStatus == 'resolved',
                    onTap: () => setState(() => _selectedStatus = 'resolved'),
                  ),
                  _buildFilterChip(
                    label: 'Dismissed ($dismissedCount)',
                    icon: Icons.remove_circle_outline_rounded,
                    isSelected: _selectedStatus == 'dismissed',
                    onTap: () => setState(() => _selectedStatus = 'dismissed'),
                  ),
                  _buildFilterChip(
                    label: 'All (${adminState.reports.length})',
                    icon: Icons.layers_rounded,
                    isSelected: _selectedStatus == 'all',
                    onTap: () => setState(() => _selectedStatus = 'all'),
                  ),
                ],
              ),
            ),

            // Target Type Sub-Filter Row
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: Row(
                children: [
                  _buildTargetTypePill(key: 'all', label: 'All Targets'),
                  _buildTargetTypePill(key: 'opportunity', label: 'Opportunities'),
                  _buildTargetTypePill(key: 'student', label: 'Students'),
                  _buildTargetTypePill(key: 'team', label: 'Teams'),
                ],
              ),
            ),

            const SizedBox(height: 6),

            // Reports List
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              color: AppColors.pastelGreenBg,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.shield_rounded, color: Color(0xFF16A34A), size: 36),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Platform is Clean!',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: context.textPrimaryColor,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _searchQuery.isNotEmpty
                                ? 'No reports matching "$_searchQuery"'
                                : 'No reports found in this category.',
                            style: TextStyle(fontSize: 13, color: context.textSecondaryColor),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 95),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final report = filtered[index];
                        return _buildReportCard(report, adminNotifier, isDark);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard(AdminReport report, AdminNotifier adminNotifier, bool isDark) {
    Color statusColor;
    Color statusBg;
    String statusLabel;
    IconData statusIcon;

    switch (report.status) {
      case ReportStatus.pending:
        statusColor = const Color(0xFFD97706);
        statusBg = const Color(0xFFFEF3C7);
        statusLabel = 'Needs Review';
        statusIcon = Icons.hourglass_top_rounded;
        break;
      case ReportStatus.resolved:
        statusColor = const Color(0xFF16A34A);
        statusBg = AppColors.pastelGreenBg;
        statusLabel = 'Resolved';
        statusIcon = Icons.check_circle_rounded;
        break;
      case ReportStatus.dismissed:
        statusColor = context.textSecondaryColor;
        statusBg = isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted;
        statusLabel = 'Dismissed';
        statusIcon = Icons.remove_circle_outline_rounded;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
          width: 1.1,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: 46px Pastel Target Icon + Category/Status Badges & Title
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTargetIcon(report.targetType),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badge row
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.pastelOrangeBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            report.targetType.name.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(statusIcon, size: 11, color: statusColor),
                              const SizedBox(width: 4),
                              Text(
                                statusLabel,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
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
                      report.targetTitle,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        color: context.textPrimaryColor,
                        letterSpacing: -0.2,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Reason Box: Clean soft warning card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurfaceMuted : const Color(0xFFFEF3C7).withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(Icons.flag_rounded, size: 15, color: Color(0xFFD97706)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Reason: ${report.reason}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Details
          Text(
            report.details,
            style: TextStyle(
              fontSize: 12.5,
              color: context.textSecondaryColor,
              height: 1.45,
            ),
          ),

          const SizedBox(height: 12),

          // Reporter info & Timestamp
          Row(
            children: [
              Icon(Icons.person_outline_rounded, size: 13, color: context.textMutedColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Reported by ${report.reportedBy}',
                  style: TextStyle(fontSize: 11.5, color: context.textSecondaryColor),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.schedule_rounded, size: 12, color: context.textMutedColor),
              const SizedBox(width: 3),
              Text(
                report.timestamp,
                style: TextStyle(fontSize: 11, color: context.textMutedColor),
              ),
            ],
          ),

          if (report.resolutionNote != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceMuted : AppColors.pastelGreenBg.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF16A34A).withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline_rounded, size: 14, color: Color(0xFF16A34A)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Action: ${report.resolutionNote}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark ? AppColors.darkTextPrimary : const Color(0xFF15803D),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (report.status == ReportStatus.pending) ...[
            const SizedBox(height: 14),
            Divider(color: isDark ? AppColors.darkBorder : AppColors.border, height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: () => _dismissReport(context, report, adminNotifier),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurfaceMuted : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
                    ),
                    child: Text(
                      'Dismiss',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: context.textSecondaryColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => _resolveReport(context, report, adminNotifier, isDark),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: AppColors.sunsetCtaGradient,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_rounded, color: Colors.white, size: 15),
                        SizedBox(width: 5),
                        Text(
                          'Resolve Issue',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ],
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

  void _resolveReport(BuildContext context, AdminReport report, AdminNotifier adminNotifier, bool isDark) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkCard : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
        ),
        title: Text(
          'Resolve Moderation Report',
          style: TextStyle(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            fontWeight: FontWeight.w900,
            fontSize: 18,
            letterSpacing: -0.3,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter resolution action taken (e.g. Content removed, user warned, or verified compliant):',
              style: TextStyle(
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
              ),
              child: TextField(
                controller: _resolutionController,
                maxLines: 2,
                style: TextStyle(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  fontSize: 13,
                ),
                decoration: InputDecoration(
                  hintText: 'Action taken...',
                  hintStyle: TextStyle(
                    color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                    fontSize: 12.5,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(14),
                ),
              ),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final note = _resolutionController.text.trim().isEmpty
                  ? 'Issue reviewed and resolved by admin'
                  : _resolutionController.text.trim();
              adminNotifier.resolveReport(report.id, note);
              _resolutionController.clear();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Report marked as Resolved 🎉'),
                  backgroundColor: AppColors.primary,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text('Resolve', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  void _dismissReport(BuildContext context, AdminReport report, AdminNotifier adminNotifier) {
    adminNotifier.dismissReport(report.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Report dismissed'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
