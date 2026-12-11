import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/admin_provider.dart';
import '../theme/admin_colors.dart';

class AdminSettingsScreen extends ConsumerStatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  ConsumerState<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends ConsumerState<AdminSettingsScreen> {
  bool _twoFactorEnabled = true;
  bool _pushNotifications = true;
  bool _autoArchiveExpired = true;
  bool _emailOnReport = true;

  void _showChangePasswordDialog() {
    final currentPw = TextEditingController();
    final newPw = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AdminColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AdminColors.border)),
        title: const Text('Change Admin Password', style: TextStyle(color: AdminColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDialogField('Current Password', currentPw, true),
            const SizedBox(height: 10),
            _buildDialogField('New Password', newPw, true),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AdminColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(adminProvider.notifier).logAdminAction(
                action: 'Password Changed',
                target: 'Security Credentials',
                details: 'Administrator password updated successfully',
                category: 'Settings',
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Password updated successfully!')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AdminColors.primary, foregroundColor: Colors.white),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogField(String label, TextEditingController controller, bool obscure) {
    return Container(
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AdminColors.border),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: const TextStyle(color: AdminColors.textPrimary, fontSize: 13),
        decoration: InputDecoration(
          hintText: label,
          hintStyle: const TextStyle(color: AdminColors.textSecondary, fontSize: 12),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(adminProvider);
    final adminNotifier = ref.read(adminProvider.notifier);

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
          'Admin Settings',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AdminColors.textPrimary),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Security & Access'),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AdminColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AdminColors.border),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.lock_reset_rounded, color: AdminColors.primary),
                    title: const Text('Change Password', style: TextStyle(color: AdminColors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Last updated 45 days ago', style: TextStyle(color: AdminColors.textSecondary, fontSize: 11)),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, color: AdminColors.textSecondary, size: 13),
                    onTap: _showChangePasswordDialog,
                  ),
                  const Divider(color: AdminColors.border, height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.security_rounded, color: AdminColors.info),
                    title: const Text('Two-Factor Authentication (2FA)', style: TextStyle(color: AdminColors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Require OTP on admin sign in', style: TextStyle(color: AdminColors.textSecondary, fontSize: 11)),
                    value: _twoFactorEnabled,
                    activeColor: AdminColors.primary,
                    onChanged: (val) => setState(() => _twoFactorEnabled = val),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            _buildSectionHeader('Platform Moderation Controls'),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AdminColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AdminColors.border),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.construction_rounded, color: AdminColors.warning),
                    title: const Text('Maintenance Mode', style: TextStyle(color: AdminColors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Pause public access for platform upgrades', style: TextStyle(color: AdminColors.textSecondary, fontSize: 11)),
                    value: adminState.isMaintenanceMode,
                    activeColor: AdminColors.warning,
                    onChanged: (val) {
                      adminNotifier.toggleMaintenanceMode();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(val ? 'Maintenance mode enabled' : 'Maintenance mode disabled')),
                      );
                    },
                  ),
                  const Divider(color: AdminColors.border, height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.auto_delete_outlined, color: AdminColors.secondaryOrange),
                    title: const Text('Auto-Archive Expired', style: TextStyle(color: AdminColors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Automatically hide opportunities with past deadlines', style: TextStyle(color: AdminColors.textSecondary, fontSize: 11)),
                    value: _autoArchiveExpired,
                    activeColor: AdminColors.primary,
                    onChanged: (val) => setState(() => _autoArchiveExpired = val),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            _buildSectionHeader('Alerts & Notifications'),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AdminColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AdminColors.border),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_active_outlined, color: AdminColors.primary),
                    title: const Text('Push Notifications', style: TextStyle(color: AdminColors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Instant alerts for pending opportunity submissions', style: TextStyle(color: AdminColors.textSecondary, fontSize: 11)),
                    value: _pushNotifications,
                    activeColor: AdminColors.primary,
                    onChanged: (val) => setState(() => _pushNotifications = val),
                  ),
                  const Divider(color: AdminColors.border, height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.email_outlined, color: AdminColors.textSecondary),
                    title: const Text('Email Alerts for Urgent Reports', style: TextStyle(color: AdminColors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Dispatch email when a student or team is reported', style: TextStyle(color: AdminColors.textSecondary, fontSize: 11)),
                    value: _emailOnReport,
                    activeColor: AdminColors.primary,
                    onChanged: (val) => setState(() => _emailOnReport = val),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            _buildSectionHeader('System Environment'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AdminColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AdminColors.border),
              ),
              child: Column(
                children: [
                  _buildSysRow('Mobile Client Build', 'Zyven Admin v2.4.0 (Release)'),
                  const Divider(color: AdminColors.border, height: 14),
                  _buildSysRow('API Gateway', 'https://api.zyven.app/v1'),
                  const Divider(color: AdminColors.border, height: 14),
                  _buildSysRow('Database Status', 'Online (14ms latency)'),
                  const Divider(color: AdminColors.border, height: 14),
                  _buildSysRow('Server Region', 'ap-south-1 (Mumbai)'),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AdminColors.textPrimary),
    );
  }

  Widget _buildSysRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary)),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AdminColors.textPrimary)),
      ],
    );
  }
}
