import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/cc_buddy_avatar.dart';
import '../../auth/providers/auth_provider.dart';
import 'image_crop_rotate_screen.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _bioCtrl;
  late TextEditingController _collegeCtrl;
  late TextEditingController _degreeCtrl;
  late TextEditingController _yearCtrl;
  late TextEditingController _githubCtrl;
  late TextEditingController _linkedinCtrl;
  late TextEditingController _portfolioCtrl;
  final TextEditingController _skillInputCtrl = TextEditingController();

  late List<String> _skills;
  String? _avatarUrl;
  final ImagePicker _picker = ImagePicker();

  static const List<String> _suggestedSkills = [
    'Flutter',
    'Python',
    'React',
    'AI/ML',
    'UI/UX',
    'Node.js',
    'Data Science',
    'Cybersecurity',
  ];

  static const List<String> _academicYears = [
    '1st Year',
    '2nd Year',
    '3rd Year',
    '4th Year',
    'Final Year',
    'Post-Graduate',
  ];

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    _nameCtrl = TextEditingController(text: user.name);
    _emailCtrl = TextEditingController(text: user.email);
    _phoneCtrl = TextEditingController(text: user.phone);
    _bioCtrl = TextEditingController(text: user.bio);
    _collegeCtrl = TextEditingController(text: user.college);
    _degreeCtrl = TextEditingController(text: user.degree);
    _yearCtrl = TextEditingController(text: user.year.isNotEmpty ? user.year : '3rd Year');
    _githubCtrl = TextEditingController(text: user.githubUrl);
    _linkedinCtrl = TextEditingController(text: user.linkedinUrl);
    _portfolioCtrl = TextEditingController(text: user.portfolioUrl);
    _skills = List<String>.from(user.skills);
    _avatarUrl = user.avatarUrl;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _bioCtrl.dispose();
    _collegeCtrl.dispose();
    _degreeCtrl.dispose();
    _yearCtrl.dispose();
    _githubCtrl.dispose();
    _linkedinCtrl.dispose();
    _portfolioCtrl.dispose();
    _skillInputCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAndCropImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        maxWidth: 1800,
        maxHeight: 1800,
        imageQuality: 92,
      );

      if (picked == null || !mounted) return;

      Uint8List? bytes;
      File? file;
      if (kIsWeb) {
        bytes = await picked.readAsBytes();
      } else {
        file = File(picked.path);
      }

      if (!mounted) return;
      final croppedResult = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (_) => ImageCropRotateScreen(
            imageFile: file,
            imageBytes: bytes,
          ),
        ),
      );

      if (croppedResult != null && mounted) {
        setState(() {
          _avatarUrl = croppedResult;
        });
        // Immediately persist avatar to state
        ref.read(authProvider.notifier).updateAvatar(croppedResult);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Profile photo updated & cropped! 📸✨'),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error accessing image: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _showImagePickerModal() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Change Profile Photo',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.photo_library_rounded, color: AppColors.primary),
                  ),
                  title: Text(
                    'Choose from Gallery / Files',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                    ),
                  ),
                  subtitle: const Text('Pick from your mobile photos with crop & rotate'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickAndCropImage(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.camera_alt_rounded, color: Color(0xFF10B981)),
                  ),
                  title: Text(
                    'Take a Photo',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                    ),
                  ),
                  subtitle: const Text('Capture new photo with your camera'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickAndCropImage(ImageSource.camera);
                  },
                ),
                if (_avatarUrl != null && _avatarUrl!.isNotEmpty)
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                    ),
                    title: const Text(
                      'Remove Custom Photo',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Colors.redAccent,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      setState(() => _avatarUrl = '');
                      ref.read(authProvider.notifier).updateAvatar('');
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _addSkill(String skill) {
    final trimmed = skill.trim();
    if (trimmed.isNotEmpty && !_skills.contains(trimmed)) {
      setState(() {
        _skills.add(trimmed);
        _skillInputCtrl.clear();
      });
    }
  }

  void _removeSkill(String skill) {
    setState(() {
      _skills.remove(skill);
    });
  }

  void _saveAllChanges() {
    if (!_formKey.currentState!.validate()) return;

    ref.read(authProvider.notifier).updateProfile(
          name: _nameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          bio: _bioCtrl.text.trim(),
          college: _collegeCtrl.text.trim(),
          degree: _degreeCtrl.text.trim(),
          year: _yearCtrl.text.trim(),
          githubUrl: _githubCtrl.text.trim(),
          linkedinUrl: _linkedinCtrl.text.trim(),
          portfolioUrl: _portfolioCtrl.text.trim(),
          avatarUrl: _avatarUrl,
          skills: _skills,
        );

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text('All profile details saved successfully! ✨'),
          ],
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            size: 24,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit Profile',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            letterSpacing: -0.4,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: _saveAllChanges,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurfaceMuted : const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_rounded, color: Colors.white, size: 16),
                    SizedBox(width: 5),
                    Text(
                      'Save',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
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
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Avatar Card with Camera Badge & Crop/Rotate Trigger
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _showImagePickerModal,
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(3.5),
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.darkCard : Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0),
                                  width: 2.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.08),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: CCBuddyAvatar(
                                size: 100,
                                imageUrl: _avatarUrl,
                                isCircular: true,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.darkCard : Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.18),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF334155) : const Color(0xFF1E293B),
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.camera_alt_rounded,
                                    color: Colors.white,
                                    size: 15,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextButton.icon(
                        onPressed: _showImagePickerModal,
                        icon: Icon(
                          Icons.crop_rotate_rounded,
                          size: 16,
                          color: isDark ? AppColors.darkTextPrimary : const Color(0xFF1E293B),
                        ),
                        label: Text(
                          'Change, Crop & Rotate Photo',
                          style: TextStyle(
                            color: isDark ? AppColors.darkTextPrimary : const Color(0xFF1E293B),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // 2. Personal Information Section
                _buildSectionHeader('PERSONAL DETAILS', isDark),
                _buildCardContainer(
                  isDark: isDark,
                  children: [
                    _buildTextField(
                      label: 'Full Name',
                      icon: Icons.person_outline_rounded,
                      controller: _nameCtrl,
                      isDark: isDark,
                      validator: (val) => (val == null || val.trim().isEmpty) ? 'Please enter your name' : null,
                    ),
                    const SizedBox(height: 14),
                    _buildTextField(
                      label: 'Email Address',
                      icon: Icons.email_outlined,
                      controller: _emailCtrl,
                      isDark: isDark,
                      keyboardType: TextInputType.emailAddress,
                      validator: (val) => (val == null || !val.contains('@')) ? 'Enter a valid email' : null,
                    ),
                    const SizedBox(height: 14),
                    _buildTextField(
                      label: 'Phone Number',
                      icon: Icons.phone_outlined,
                      controller: _phoneCtrl,
                      isDark: isDark,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 14),
                    _buildTextField(
                      label: 'Bio / About Me',
                      icon: Icons.edit_note_rounded,
                      controller: _bioCtrl,
                      isDark: isDark,
                      maxLines: 3,
                      hintText: 'Share a short summary about your passion and aspirations...',
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // 3. Academic Details
                _buildSectionHeader('ACADEMIC & CAMPUS', isDark),
                _buildCardContainer(
                  isDark: isDark,
                  children: [
                    _buildTextField(
                      label: 'College / University',
                      icon: Icons.school_outlined,
                      controller: _collegeCtrl,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 14),
                    _buildTextField(
                      label: 'Degree & Major',
                      icon: Icons.workspace_premium_outlined,
                      controller: _degreeCtrl,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 14),
                    _buildYearDropdown(isDark),
                  ],
                ),

                const SizedBox(height: 22),

                // 4. Skills & Expertise Section
                _buildSectionHeader('SKILLS & INTERESTS', isDark),
                _buildCardContainer(
                  isDark: isDark,
                  children: [
                    // Input row
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _skillInputCtrl,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Add skill (e.g. Flutter, PyTorch)',
                              hintStyle: TextStyle(
                                color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                                fontSize: 13,
                              ),
                              filled: true,
                              fillColor: isDark ? AppColors.darkCardSoft : AppColors.surfaceMuted,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            onSubmitted: _addSkill,
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () => _addSkill(_skillInputCtrl.text),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          child: const Text('Add', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Active Skills Chips
                    if (_skills.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _skills.map((skill) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.primary.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  skill,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                GestureDetector(
                                  onTap: () => _removeSkill(skill),
                                  child: const Icon(
                                    Icons.close_rounded,
                                    size: 15,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),

                    const SizedBox(height: 14),
                    Text(
                      'Suggested Skills:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _suggestedSkills.where((s) => !_skills.contains(s)).map((suggestion) {
                        return ActionChip(
                          label: Text(
                            '+ $suggestion',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                            ),
                          ),
                          backgroundColor: isDark ? AppColors.darkCardSoft : AppColors.surfaceMuted,
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          onPressed: () => _addSkill(suggestion),
                        );
                      }).toList(),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // 5. Social & Portfolio Profiles
                _buildSectionHeader('SOCIAL & PORTFOLIO', isDark),
                _buildCardContainer(
                  isDark: isDark,
                  children: [
                    _buildTextField(
                      label: 'GitHub Profile',
                      icon: Icons.code_rounded,
                      controller: _githubCtrl,
                      isDark: isDark,
                      hintText: 'github.com/username',
                    ),
                    const SizedBox(height: 14),
                    _buildTextField(
                      label: 'LinkedIn Profile',
                      icon: Icons.link_rounded,
                      controller: _linkedinCtrl,
                      isDark: isDark,
                      hintText: 'linkedin.com/in/username',
                    ),
                    const SizedBox(height: 14),
                    _buildTextField(
                      label: 'Personal Website / Portfolio',
                      icon: Icons.language_rounded,
                      controller: _portfolioCtrl,
                      isDark: isDark,
                      hintText: 'https://myportfolio.com',
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // 6. Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: _saveAllChanges,
                    child: const Text(
                      'Save All Changes',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          color: isDark ? AppColors.darkTextMuted : AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildCardContainer({required bool isDark, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
          width: 1.1,
        ),
        boxShadow: isDark ? null : AppColors.softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    required bool isDark,
    String? hintText,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(
              color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
              fontSize: 13,
            ),
            filled: true,
            fillColor: isDark ? AppColors.darkCardSoft : AppColors.surfaceMuted,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.border,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: isDark ? AppColors.darkBorder : AppColors.border,
              ),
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

  Widget _buildYearDropdown(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.primary),
            SizedBox(width: 6),
            Text(
              'Academic Year',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCardSoft : AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.border,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: _academicYears.contains(_yearCtrl.text) ? _yearCtrl.text : _academicYears[2],
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
              dropdownColor: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(16),
              items: _academicYears.map((year) {
                return DropdownMenuItem(
                  value: year,
                  child: Text(
                    year,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _yearCtrl.text = val);
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}
