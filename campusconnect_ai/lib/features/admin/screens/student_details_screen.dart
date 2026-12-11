import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/admin_models.dart';
import '../providers/admin_provider.dart';
import '../theme/admin_colors.dart';

class StudentDetailsScreen extends ConsumerWidget {
  final String studentId;

  const StudentDetailsScreen({super.key, required this.studentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adminState = ref.watch(adminProvider);
    final adminNotifier = ref.read(adminProvider.notifier);
    final student = adminState.students.where((s) => s.id == studentId).firstOrNull;

    if (student == null) {
      return Scaffold(
        backgroundColor: AdminColors.background,
        appBar: AppBar(
          backgroundColor: AdminColors.background,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AdminColors.textPrimary),
            onPressed: () => context.pop(),
          ),
          title: const Text('Student Details', style: TextStyle(color: AdminColors.textPrimary)),
        ),
        body: const Center(
          child: Text('Student not found', style: TextStyle(color: AdminColors.textSecondary)),
        ),
      );
    }

    Color statusColor;
    String statusLabel;
    switch (student.status) {
      case StudentAccountStatus.active:
        statusColor = AdminColors.success;
        statusLabel = 'Active Account';
        break;
      case StudentAccountStatus.flagged:
        statusColor = AdminColors.warning;
        statusLabel = 'Flagged for Review';
        break;
      case StudentAccountStatus.suspended:
        statusColor = AdminColors.error;
        statusLabel = 'Account Suspended';
        break;
    }

    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        backgroundColor: AdminColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AdminColors.textPrimary, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Student Profile',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AdminColors.textPrimary),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Student Profile Header Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AdminColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AdminColors.border),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AdminColors.surface,
                    child: Text(
                      student.name.isNotEmpty ? student.name[0].toUpperCase() : '?',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AdminColors.primary),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                student.name,
                                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AdminColors.textPrimary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (student.isVerified) ...[
                              const SizedBox(width: 4),
                              const Icon(Icons.verified, size: 16, color: AdminColors.info),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(student.email, style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            statusLabel,
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Academic details
            const Text(
              'Academic & Platform Information',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AdminColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AdminColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AdminColors.border),
              ),
              child: Column(
                children: [
                  _buildRow('College', student.college),
                  const Divider(color: AdminColors.border, height: 16),
                  _buildRow('Degree', student.degree),
                  const Divider(color: AdminColors.border, height: 16),
                  _buildRow('Year of Study', student.year),
                  const Divider(color: AdminColors.border, height: 16),
                  _buildRow('Registered Date', student.registeredDate),
                  const Divider(color: AdminColors.border, height: 16),
                  _buildRow('Applications Submitted', '${student.applicationsCount}'),
                  const Divider(color: AdminColors.border, height: 16),
                  _buildRow('Safety Reports Count', '${student.reportsCount}'),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Student Skills
            const Text(
              'Profile Skills',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AdminColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: student.skills.map((s) {
                return Chip(
                  backgroundColor: AdminColors.surface,
                  side: const BorderSide(color: AdminColors.border),
                  label: Text(s, style: const TextStyle(color: AdminColors.textPrimary, fontSize: 12)),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // Moderation Actions
            const Text(
              'Account Moderation & Controls',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AdminColors.textPrimary),
            ),
            const SizedBox(height: 10),

            // Toggle verification
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AdminColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AdminColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_user_outlined, color: AdminColors.info, size: 22),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Student Verification Badge', style: TextStyle(color: AdminColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
                        Text('Grants trust badge on team listings', style: TextStyle(color: AdminColors.textSecondary, fontSize: 11)),
                      ],
                    ),
                  ),
                  Switch(
                    value: student.isVerified,
                    onChanged: (val) {
                      adminNotifier.toggleStudentVerification(student.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(val ? 'Student verified' : 'Student unverified')),
                      );
                    },
                    activeColor: AdminColors.primary,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Status changer buttons
            Row(
              children: [
                if (student.status != StudentAccountStatus.active)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        adminNotifier.updateStudentStatus(student.id, StudentAccountStatus.active);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Student account set to Active')),
                        );
                      },
                      icon: const Icon(Icons.check_circle_outline, size: 16),
                      label: const Text('Reactivate'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminColors.success,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                if (student.status != StudentAccountStatus.flagged) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        adminNotifier.updateStudentStatus(student.id, StudentAccountStatus.flagged, note: 'Flagged for moderation inspection');
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Student marked as Flagged')),
                        );
                      },
                      icon: const Icon(Icons.flag_outlined, size: 16),
                      label: const Text('Flag Account'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AdminColors.warning,
                        side: const BorderSide(color: AdminColors.warning),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
                if (student.status != StudentAccountStatus.suspended) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _confirmSuspend(context, student, adminNotifier),
                      icon: const Icon(Icons.block, size: 16),
                      label: const Text('Suspend'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminColors.error,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary, fontWeight: FontWeight.w600)),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AdminColors.textPrimary)),
      ],
    );
  }

  void _confirmSuspend(BuildContext context, AdminStudent student, AdminNotifier adminNotifier) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AdminColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AdminColors.border)),
        title: const Text('Suspend Student Account?', style: TextStyle(color: AdminColors.textPrimary)),
        content: Text(
          'Suspending ${student.name} will immediately revoke their ability to apply to opportunities or join teams.',
          style: const TextStyle(color: AdminColors.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AdminColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              adminNotifier.updateStudentStatus(student.id, StudentAccountStatus.suspended, note: 'Admin moderation policy violation');
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account suspended')));
            },
            style: ElevatedButton.styleFrom(backgroundColor: AdminColors.error, foregroundColor: Colors.white),
            child: const Text('Confirm Suspend'),
          ),
        ],
      ),
    );
  }
}
