import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../models/admin_models.dart';
import '../providers/admin_provider.dart';

class StudentManagementScreen extends ConsumerStatefulWidget {
  const StudentManagementScreen({super.key});

  @override
  ConsumerState<StudentManagementScreen> createState() => _StudentManagementScreenState();
}

class _StudentManagementScreenState extends ConsumerState<StudentManagementScreen> {
  String _selectedStatus = 'all'; // all, active, flagged, suspended
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildFilterChip(String key, String label) {
    final isSelected = _selectedStatus == key;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => _selectedStatus = key),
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
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected
                  ? Colors.white
                  : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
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

    final filteredStudents = adminState.students.where((s) {
      if (_selectedStatus == 'active' && s.status != StudentAccountStatus.active) return false;
      if (_selectedStatus == 'flagged' && s.status != StudentAccountStatus.flagged) return false;
      if (_selectedStatus == 'suspended' && s.status != StudentAccountStatus.suspended) return false;

      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return s.name.toLowerCase().contains(q) ||
            s.email.toLowerCase().contains(q) ||
            s.college.toLowerCase().contains(q) ||
            s.degree.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: context.textPrimaryColor, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Student Directory',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: context.textPrimaryColor),
        ),
      ),
      body: Column(
        children: [
          // Search Box (Student Explore Style)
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
                  hintText: 'Search by name, email, college...',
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

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Row(
              children: [
                _buildFilterChip('all', 'All (${adminState.students.length})'),
                _buildFilterChip('active', 'Active (${adminState.students.where((s) => s.status == StudentAccountStatus.active).length})'),
                _buildFilterChip('flagged', 'Flagged (${adminState.students.where((s) => s.status == StudentAccountStatus.flagged).length})'),
                _buildFilterChip('suspended', 'Suspended (${adminState.students.where((s) => s.status == StudentAccountStatus.suspended).length})'),
              ],
            ),
          ),

          const SizedBox(height: 6),

          // Students List
          Expanded(
            child: filteredStudents.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.person_off_outlined, color: context.textMutedColor, size: 36),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No students match the criteria',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.textPrimaryColor),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: filteredStudents.length,
                    itemBuilder: (context, index) {
                      final student = filteredStudents[index];
                      return _buildStudentCard(student, adminNotifier, isDark);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentCard(AdminStudent student, AdminNotifier adminNotifier, bool isDark) {
    Color statusColor;
    Color statusBg;
    String statusLabel;
    switch (student.status) {
      case StudentAccountStatus.active:
        statusColor = const Color(0xFF16A34A);
        statusBg = AppColors.pastelGreenBg;
        statusLabel = 'Active';
        break;
      case StudentAccountStatus.flagged:
        statusColor = const Color(0xFFD97706);
        statusBg = const Color(0xFFFEF3C7);
        statusLabel = 'Flagged';
        break;
      case StudentAccountStatus.suspended:
        statusColor = const Color(0xFFDC2626);
        statusBg = AppColors.pastelPinkBg;
        statusLabel = 'Suspended';
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: student.status == StudentAccountStatus.flagged
              ? const Color(0xFFF59E0B).withValues(alpha: 0.4)
              : student.status == StudentAccountStatus.suspended
                  ? const Color(0xFFDC2626).withValues(alpha: 0.4)
                  : (isDark ? AppColors.darkBorder : AppColors.border),
          width: 1.1,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/admin/students/details/${student.id}'),
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Avatar
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.pastelOrangeBg,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Text(
                          student.name.isNotEmpty ? student.name[0].toUpperCase() : '?',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  student.name,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                    color: context.textPrimaryColor,
                                    letterSpacing: -0.2,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: statusBg,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  statusLabel,
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: statusColor),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            student.email,
                            style: TextStyle(fontSize: 12, color: context.textSecondaryColor),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${student.degree} • ${student.college}',
                            style: TextStyle(fontSize: 11.5, color: context.textMutedColor),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(color: isDark ? AppColors.darkBorder : AppColors.border, height: 1),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      'Joined: ${student.registeredDate}',
                      style: TextStyle(fontSize: 11, color: context.textMutedColor),
                    ),
                    const Spacer(),
                    if (student.status == StudentAccountStatus.suspended)
                      GestureDetector(
                        onTap: () {
                          adminNotifier.updateStudentStatus(student.id, StudentAccountStatus.active);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Reactivated ${student.name}'),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.pastelGreenBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('Reactivate', style: TextStyle(color: Color(0xFF16A34A), fontSize: 11.5, fontWeight: FontWeight.bold)),
                        ),
                      )
                    else ...[
                      GestureDetector(
                        onTap: () {
                          final newStatus = student.status == StudentAccountStatus.flagged
                              ? StudentAccountStatus.active
                              : StudentAccountStatus.flagged;
                          adminNotifier.updateStudentStatus(student.id, newStatus);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            student.status == StudentAccountStatus.flagged ? 'Clear Flag' : 'Flag',
                            style: TextStyle(
                              color: student.status == StudentAccountStatus.flagged ? const Color(0xFF16A34A) : const Color(0xFFD97706),
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _confirmSuspend(context, student, adminNotifier, isDark),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.pastelPinkBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('Suspend', style: TextStyle(color: Color(0xFFDC2626), fontSize: 11.5, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmSuspend(BuildContext context, AdminStudent student, AdminNotifier adminNotifier, bool isDark) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkCard : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
        ),
        title: Text(
          'Suspend Account?',
          style: TextStyle(color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary, fontWeight: FontWeight.w900),
        ),
        content: Text(
          'Are you sure you want to suspend "${student.name}"? They will lose access to applications and teams.',
          style: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              adminNotifier.updateStudentStatus(student.id, StudentAccountStatus.suspended);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Suspended ${student.name}'),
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
            child: const Text('Suspend'),
          ),
        ],
      ),
    );
  }
}
