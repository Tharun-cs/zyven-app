import 'dart:convert' show base64Encode;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/cc_buddy_avatar.dart';
import '../../auth/providers/auth_provider.dart';
import '../../opportunities/providers/opportunity_provider.dart';
import '../../profile/widgets/camera_capture_helper.dart';
import '../../profile/widgets/crop_profile_photo_dialog.dart';
import '../providers/admin_provider.dart';

class AdminProfileScreen extends ConsumerStatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  ConsumerState<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends ConsumerState<AdminProfileScreen> {
  String _adminName = 'Chief Administrator';
  String _adminRole = 'Lead Campus Moderator • Operations';
  String _adminDepartment = 'Campus Connect Administration Directorate';
  String _adminCampus = 'Stanford University • Main Campus';
  String _adminBio = 'Overseeing student opportunity approvals, campus organizations, and platform integrity.';

  Future<void> _pickAndSetImage(ImageSource source) async {
    try {
      Uint8List? rawBytes;

      if (source == ImageSource.camera) {
        if (kIsWeb) {
          rawBytes = await CameraCaptureHelper.captureFromCamera(context);
        } else {
          final picker = ImagePicker();
          final XFile? file = await picker.pickImage(
            source: ImageSource.camera,
            preferredCameraDevice: CameraDevice.front,
            maxWidth: 1200,
            maxHeight: 1200,
            imageQuality: 90,
          );
          if (file != null) {
            rawBytes = await file.readAsBytes();
          }
        }
      } else {
        final picker = ImagePicker();
        final XFile? file = await picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 1200,
          maxHeight: 1200,
          imageQuality: 90,
        );
        if (file != null) {
          rawBytes = await file.readAsBytes();
        }
      }

      if (rawBytes == null || rawBytes.isEmpty) return;
      if (!mounted) return;

      final croppedBytes = await CropProfilePhotoDialog.show(context, rawBytes);
      if (croppedBytes != null) {
        final base64Str = base64Encode(croppedBytes);
        final avatarData = 'data:image/png;base64,$base64Str';
        ref.read(authProvider.notifier).updateAvatar(avatarData);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Admin photo updated successfully! 📸'),
              backgroundColor: AppColors.primary,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not access camera/photo: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showPhotoOptions() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentPhoto = ref.watch(authProvider).user.avatarUrl;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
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
              const SizedBox(height: 16),
              Text(
                'Admin Profile Photo',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Select a professional photo for your administrative identity card.',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.pastelOrangeBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.photo_library_rounded, color: AppColors.primary, size: 22),
                ),
                title: Text(
                  'Choose from Gallery',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                ),
                subtitle: const Text('Pick from your saved device photos', style: TextStyle(fontSize: 11)),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _pickAndSetImage(ImageSource.gallery);
                },
              ),
              const SizedBox(height: 6),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.pastelBlueBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.camera_alt_rounded, color: Color(0xFF0284C7), size: 22),
                ),
                title: Text(
                  'Take Photo with Camera',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                ),
                subtitle: const Text('Capture with camera & frame', style: TextStyle(fontSize: 11)),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _pickAndSetImage(ImageSource.camera);
                },
              ),
              if (currentPhoto.isNotEmpty) ...[
                const SizedBox(height: 6),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFDC2626), size: 22),
                  ),
                  title: const Text(
                    'Remove Photo',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                  subtitle: const Text('Revert to default administrator emblem', style: TextStyle(fontSize: 11)),
                  onTap: () {
                    ref.read(authProvider.notifier).updateAvatar('');
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Profile photo removed'),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showEditProfileSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final nameCtrl = TextEditingController(text: _adminName);
    final roleCtrl = TextEditingController(text: _adminRole);
    final deptCtrl = TextEditingController(text: _adminDepartment);
    final campusCtrl = TextEditingController(text: _adminCampus);
    final bioCtrl = TextEditingController(text: _adminBio);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.88,
          ),
          child: Padding(
            padding: EdgeInsets.only(
              left: 22,
              right: 22,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Edit Admin Profile',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Update official credentials and administrative profile',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                      ),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        _buildEditField(label: 'Admin Name', controller: nameCtrl, isDark: isDark),
                        const SizedBox(height: 12),
                        _buildEditField(label: 'Official Title', controller: roleCtrl, isDark: isDark),
                        const SizedBox(height: 12),
                        _buildEditField(label: 'Campus / Institution', controller: campusCtrl, isDark: isDark),
                        const SizedBox(height: 12),
                        _buildEditField(label: 'Department', controller: deptCtrl, isDark: isDark),
                        const SizedBox(height: 12),
                        _buildEditField(label: 'Admin Bio / Mission', controller: bioCtrl, isDark: isDark, maxLines: 3),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () {
                      setState(() {
                        _adminName = nameCtrl.text.trim();
                        _adminRole = roleCtrl.text.trim();
                        _adminCampus = campusCtrl.text.trim();
                        _adminDepartment = deptCtrl.text.trim();
                        _adminBio = bioCtrl.text.trim();
                      });
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Admin Profile updated successfully! ✨'),
                          backgroundColor: AppColors.primary,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    },
                    child: const Text(
                      'Save Changes',
                      style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEditField({
    required String label,
    required TextEditingController controller,
    required bool isDark,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: isDark ? AppColors.darkCardSoft : AppColors.surfaceMuted,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  void _showLogoutDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkCard : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.border),
        ),
        title: Text(
          'Admin Logout',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        content: Text(
          'Are you sure you want to end your administrative session? You will need your master credentials to sign back in.',
          style: TextStyle(
            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            fontSize: 13.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(authProvider.notifier).signOut();
              context.go('/auth/signin');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final oppState = ref.watch(opportunityProvider);
    final adminState = ref.watch(adminProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pendingApprovals = oppState.allOpportunities.where((o) => o.reviewStatus == 'pending').length;
    final pendingReports = adminState.pendingReportsCount;
    final liveOpps = oppState.allOpportunities.where((o) => o.reviewStatus == 'approved' && !o.isExpired).length;
    final totalStudents = adminState.students.length;

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        title: Text(
          'Admin Profile',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: context.textPrimaryColor,
            letterSpacing: -0.4,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.settings_outlined,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              size: 22,
            ),
            tooltip: 'Admin Settings',
            onPressed: () => context.push('/admin/settings'),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16, left: 4),
            child: GestureDetector(
              onTap: _showEditProfileSheet,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  gradient: AppColors.sunsetCtaGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.28),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.edit_rounded, color: Colors.white, size: 14),
                    SizedBox(width: 5),
                    Text(
                      'Edit',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Identity Card (Matching student profile card style)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                    width: 1.1,
                  ),
                  boxShadow: isDark ? null : AppColors.softCardShadow,
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _showPhotoOptions,
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF8E53), Color(0xFFFF5E36)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(alpha: 0.25),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: authState.user.avatarUrl.isNotEmpty
                                ? CCBuddyAvatar(
                                    size: 84,
                                    imageUrl: authState.user.avatarUrl,
                                  )
                                : const CircleAvatar(
                                    radius: 42,
                                    backgroundColor: Color(0xFFFFF1EB),
                                    child: Icon(
                                      Icons.admin_panel_settings_rounded,
                                      size: 44,
                                      color: AppColors.primary,
                                    ),
                                  ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark ? AppColors.darkCard : Colors.white,
                                width: 2.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.18),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 15,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _showPhotoOptions,
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.photo_camera_outlined, size: 13, color: AppColors.primary),
                          SizedBox(width: 4),
                          Text(
                            'Change Photo',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _adminName,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _adminRole,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _adminCampus,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _adminBio,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                        color: isDark ? AppColors.darkTextMuted : AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Badges Pill
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: [
                        _buildBadge(
                          label: 'SUPER ADMIN • FULL ACCESS',
                          bg: AppColors.pastelOrangeBg,
                          text: AppColors.pastelOrangeText,
                          icon: Icons.verified_user_rounded,
                        ),
                        _buildBadge(
                          label: 'STANFORD FACULTY',
                          bg: AppColors.pastelBlueBg,
                          text: AppColors.pastelBlueText,
                          icon: Icons.account_balance_rounded,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // 2. Admin Stats Row (Matching Student Profile _buildStatCard)
              Row(
                children: [
                  _buildStatCard(
                    context: context,
                    count: '$pendingApprovals',
                    label: 'Approvals',
                    color: AppColors.pastelOrangeIcon,
                    bgColor: AppColors.pastelOrangeBg,
                    icon: Icons.fact_check_rounded,
                    onTap: () => context.push('/admin/approvals'),
                  ),
                  const SizedBox(width: 8),
                  _buildStatCard(
                    context: context,
                    count: '$pendingReports',
                    label: 'Reports',
                    color: const Color(0xFFEF4444),
                    bgColor: AppColors.pastelPinkBg,
                    icon: Icons.shield_rounded,
                    onTap: () => context.push('/admin/reports'),
                  ),
                  const SizedBox(width: 8),
                  _buildStatCard(
                    context: context,
                    count: '$liveOpps',
                    label: 'Live Opps',
                    color: AppColors.pastelBlueIcon,
                    bgColor: AppColors.pastelBlueBg,
                    icon: Icons.local_activity_rounded,
                    onTap: () => context.push('/admin/opportunities'),
                  ),
                  const SizedBox(width: 8),
                  _buildStatCard(
                    context: context,
                    count: '$totalStudents',
                    label: 'Students',
                    color: AppColors.pastelGreenIcon,
                    bgColor: AppColors.pastelGreenBg,
                    icon: Icons.school_rounded,
                    onTap: () => context.push('/admin/students'),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 3. Group: MANAGEMENT & DIRECTORIES
              _buildGroupCard(
                context: context,
                sectionTitle: 'MANAGEMENT & DIRECTORIES',
                items: [
                  _buildProfileTile(
                    context: context,
                    icon: Icons.person_search_rounded,
                    squircleBg: AppColors.pastelOrangeBg,
                    iconColor: AppColors.primary,
                    title: 'Student Accounts',
                    subtitle: 'Moderate student profiles, verifications & flags',
                    onTap: () => context.push('/admin/students'),
                  ),
                  _buildProfileTile(
                    context: context,
                    icon: Icons.verified_user_outlined,
                    squircleBg: AppColors.pastelBlueBg,
                    iconColor: AppColors.infoBlue,
                    title: 'Organizer Directory',
                    subtitle: 'Verify campus clubs & enterprise partner firms',
                    onTap: () => context.push('/admin/organizers'),
                  ),
                  _buildProfileTile(
                    context: context,
                    icon: Icons.groups_outlined,
                    squircleBg: AppColors.pastelGreenBg,
                    iconColor: AppColors.pastelGreenText,
                    title: 'Team Directory',
                    subtitle: 'Inspect team collaborations and project rosters',
                    onTap: () => context.push('/admin/teams'),
                  ),
                  _buildProfileTile(
                    context: context,
                    icon: Icons.history_toggle_off_rounded,
                    squircleBg: AppColors.pastelPinkBg,
                    iconColor: AppColors.pastelPinkText,
                    title: 'Expired Opportunities',
                    subtitle: 'View archived opportunities & timeline logs',
                    showDivider: false,
                    onTap: () => context.push('/admin/opportunities/expired'),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // 4. Group: PLATFORM & SYSTEM METRICS
              _buildGroupCard(
                context: context,
                sectionTitle: 'PLATFORM & SYSTEM METRICS',
                items: [
                  _buildProfileTile(
                    context: context,
                    icon: Icons.analytics_outlined,
                    squircleBg: AppColors.pastelBlueBg,
                    iconColor: AppColors.infoBlue,
                    title: 'System Analytics',
                    subtitle: 'KPIs, category distribution & skill metrics',
                    onTap: () => context.push('/admin/analytics'),
                  ),
                  _buildProfileTile(
                    context: context,
                    icon: Icons.history_edu_rounded,
                    squircleBg: AppColors.lavender,
                    iconColor: AppColors.primary,
                    title: 'Audit & Activity Logs',
                    subtitle: 'Trace of moderator approvals, edits & actions',
                    onTap: () => context.push('/admin/logs'),
                  ),
                  _buildProfileTile(
                    context: context,
                    icon: Icons.chat_bubble_outline_rounded,
                    squircleBg: AppColors.pastelGreenBg,
                    iconColor: AppColors.pastelGreenText,
                    title: 'User Feedback',
                    subtitle: 'In-app user reviews, bug reports & suggestions',
                    onTap: () => context.push('/admin/feedback'),
                  ),
                  _buildProfileTile(
                    context: context,
                    icon: Icons.campaign_outlined,
                    squircleBg: AppColors.pastelOrangeBg,
                    iconColor: AppColors.primary,
                    title: 'Broadcast Notification',
                    subtitle: 'Send university-wide push notifications & alerts',
                    showDivider: false,
                    onTap: () => context.push('/admin/notifications'),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // 5. Group: PREFERENCES & SECURITY
              _buildGroupCard(
                context: context,
                sectionTitle: 'PREFERENCES & CONTROL',
                items: [
                  _buildProfileTile(
                    context: context,
                    icon: Icons.shield_outlined,
                    squircleBg: AppColors.pastelOrangeBg,
                    iconColor: AppColors.primary,
                    title: 'Admin Security & Access',
                    subtitle: 'Two-factor auth, session limits & master keys',
                    onTap: () => context.push('/admin/settings'),
                  ),
                  _buildProfileTile(
                    context: context,
                    icon: Icons.tune_rounded,
                    squircleBg: AppColors.pastelBlueBg,
                    iconColor: AppColors.infoBlue,
                    title: 'Platform Settings',
                    subtitle: 'Campus branding, rules & notification prefs',
                    onTap: () => context.push('/admin/settings'),
                  ),
                  _buildProfileTile(
                    context: context,
                    icon: Icons.swap_horiz_rounded,
                    squircleBg: AppColors.pastelGreenBg,
                    iconColor: AppColors.pastelGreenText,
                    title: 'Switch to Student View',
                    subtitle: 'Instantly preview the student portal experience',
                    showDivider: false,
                    onTap: () => context.go('/home'),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // 6. Sign Out Button
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _showLogoutDialog,
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.3),
                        width: 1.2,
                      ),
                      boxShadow: isDark
                          ? null
                          : [
                              BoxShadow(
                                color: AppColors.error.withValues(alpha: 0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout_rounded, color: AppColors.error, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Sign Out',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge({
    required String label,
    required Color bg,
    required Color text,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: text),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: text,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required String count,
    required String label,
    required Color color,
    required Color bgColor,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.border,
                width: 1.1,
              ),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurfaceMuted : bgColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Icon(icon, color: color, size: 18),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  count,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGroupCard({
    required BuildContext context,
    required String sectionTitle,
    required List<Widget> items,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            sectionTitle,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
              color: isDark ? AppColors.darkTextMuted : AppColors.textSecondary,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.border,
              width: 1,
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
          child: Column(
            children: items,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileTile({
    required BuildContext context,
    required IconData icon,
    required Color squircleBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool showDivider = true,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurfaceMuted : squircleBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Icon(icon, color: iconColor, size: 20),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 1,
            indent: 70,
            endIndent: 16,
            color: isDark ? AppColors.darkDivider : AppColors.divider,
          ),
      ],
    );
  }
}
