import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../opportunities/models/opportunity.dart';
import '../../opportunities/providers/opportunity_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../providers/admin_provider.dart';
import '../theme/admin_colors.dart';

class AddOpportunityScreen extends ConsumerStatefulWidget {
  const AddOpportunityScreen({super.key});

  @override
  ConsumerState<AddOpportunityScreen> createState() => _AddOpportunityScreenState();
}

class _AddOpportunityScreenState extends ConsumerState<AddOpportunityScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _organizerController = TextEditingController();
  final _organizerTypeController = TextEditingController(text: 'Enterprise');
  final _dateRangeController = TextEditingController(text: 'Nov 15 - Nov 20, 2026');
  final _deadlineController = TextEditingController(text: 'Nov 10, 2026');
  final _cityController = TextEditingController();
  final _teamSizeController = TextEditingController(text: '2 - 4 Members');
  final _prizeController = TextEditingController();
  final _stipendController = TextEditingController();
  final _feeController = TextEditingController(text: 'Free');
  final _aboutController = TextEditingController();
  final _eligibilityController = TextEditingController(text: 'Open to all undergraduate & postgraduate college students.');
  final _officialSourceController = TextEditingController();
  final _applyUrlController = TextEditingController();
  final _skillInputController = TextEditingController();

  OpportunityType _selectedType = OpportunityType.hackathon;
  String _selectedMode = 'Online';
  final List<String> _skills = ['Flutter', 'Python'];
  bool _publishImmediately = true;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _organizerController.dispose();
    _organizerTypeController.dispose();
    _dateRangeController.dispose();
    _deadlineController.dispose();
    _cityController.dispose();
    _teamSizeController.dispose();
    _prizeController.dispose();
    _stipendController.dispose();
    _feeController.dispose();
    _aboutController.dispose();
    _eligibilityController.dispose();
    _officialSourceController.dispose();
    _applyUrlController.dispose();
    _skillInputController.dispose();
    super.dispose();
  }

  void _addSkill() {
    final skill = _skillInputController.text.trim();
    if (skill.isNotEmpty && !_skills.contains(skill)) {
      setState(() {
        _skills.add(skill);
        _skillInputController.clear();
      });
    }
  }

  void _saveOpportunity() {
    if (!_formKey.currentState!.validate()) return;
    if (_skills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one required skill')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final id = 'opp-adm-${DateTime.now().millisecondsSinceEpoch}';
    final opp = Opportunity(
      id: id,
      title: _titleController.text.trim(),
      type: _selectedType,
      organizer: _organizerController.text.trim(),
      organizerType: _organizerTypeController.text.trim(),
      dateRange: _dateRangeController.text.trim(),
      deadline: _deadlineController.text.trim(),
      mode: _selectedMode,
      city: _cityController.text.trim().isEmpty ? null : _cityController.text.trim(),
      location: _selectedMode == 'Online' ? 'Remote' : (_cityController.text.trim().isEmpty ? 'Campus' : _cityController.text.trim()),
      teamSize: _teamSizeController.text.trim(),
      prize: _prizeController.text.trim().isEmpty ? null : _prizeController.text.trim(),
      stipend: _stipendController.text.trim().isEmpty ? null : _stipendController.text.trim(),
      participationFee: _feeController.text.trim(),
      requiredSkills: _skills,
      about: _aboutController.text.trim(),
      eligibility: _eligibilityController.text.trim(),
      eligibleYears: 'All Years',
      officialSource: _officialSourceController.text.trim().isEmpty ? 'https://zyven.internal' : _officialSourceController.text.trim(),
      applyUrl: _applyUrlController.text.trim().isEmpty ? 'https://zyven.internal/apply' : _applyUrlController.text.trim(),
      isVerified: true,
      reviewStatus: _publishImmediately ? 'approved' : 'draft',
      deadlineDate: DateTime.now().add(const Duration(days: 30)),
    );

    ref.read(opportunityProvider.notifier).addDirectOpportunity(opp);

    // Audit log
    ref.read(adminProvider.notifier).logAdminAction(
      action: _publishImmediately ? 'Created & Published Opportunity' : 'Created Draft Opportunity',
      target: opp.title,
      details: 'Added under ${opp.type.singularLabel} (${opp.organizer})',
      category: 'Opportunity',
    );

    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AdminColors.surface,
        content: Text(
          _publishImmediately ? 'Opportunity published successfully!' : 'Opportunity saved to drafts.',
          style: const TextStyle(color: AdminColors.textPrimary),
        ),
      ),
    );

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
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
          'Create Opportunity',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: context.textPrimaryColor),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('Opportunity Essentials'),
              const SizedBox(height: 12),

              _buildTextField(
                label: 'Title *',
                controller: _titleController,
                hint: 'e.g. National FinTech Hackathon 2026',
                validator: (v) => v == null || v.trim().isEmpty ? 'Title is required' : null,
              ),
              const SizedBox(height: 14),

              // Type & Mode Row
              Row(
                children: [
                  Expanded(
                    child: _buildDropdown<OpportunityType>(
                      label: 'Category *',
                      value: _selectedType,
                      items: OpportunityType.values.map((t) {
                        return DropdownMenuItem(value: t, child: Text(t.singularLabel));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedType = val);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDropdown<String>(
                      label: 'Event Mode *',
                      value: _selectedMode,
                      items: ['Online', 'Hybrid', 'On Campus'].map((m) {
                        return DropdownMenuItem(value: m, child: Text(m));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedMode = val);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Organizer & Type
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      label: 'Organizer Name *',
                      controller: _organizerController,
                      hint: 'e.g. Microsoft Learn Student Club',
                      validator: (v) => v == null || v.trim().isEmpty ? 'Organizer is required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      label: 'Organizer Type',
                      controller: _organizerTypeController,
                      hint: 'Enterprise, College Club, etc.',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Dates & Deadlines
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      label: 'Event Dates',
                      controller: _dateRangeController,
                      hint: 'e.g. Nov 15 - 20, 2026',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      label: 'Application Deadline *',
                      controller: _deadlineController,
                      hint: 'e.g. Nov 10, 2026',
                      validator: (v) => v == null || v.trim().isEmpty ? 'Deadline is required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Team size & City
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      label: 'Team Size',
                      controller: _teamSizeController,
                      hint: 'Individual / 2-4 Members',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      label: 'City / Campus',
                      controller: _cityController,
                      hint: 'e.g. Bangalore, Remote',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
              _buildSectionHeader('Rewards & Eligibility'),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      label: 'Prize Pool',
                      controller: _prizeController,
                      hint: '₹1,50,000 or Cash + Swags',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      label: 'Stipend (for Internships)',
                      controller: _stipendController,
                      hint: '₹25,000 / month',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              _buildTextField(
                label: 'Participation Fee',
                controller: _feeController,
                hint: 'Free / ₹100',
              ),
              const SizedBox(height: 14),

              _buildTextField(
                label: 'Eligibility Criteria',
                controller: _eligibilityController,
                hint: 'All colleges, 1st to 4th year students',
                maxLines: 2,
              ),

              const SizedBox(height: 24),
              _buildSectionHeader('Required Skills (Tags)'),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AdminColors.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AdminColors.border),
                      ),
                      child: TextField(
                        controller: _skillInputController,
                        style: const TextStyle(color: AdminColors.textPrimary, fontSize: 13),
                        onSubmitted: (_) => _addSkill(),
                        decoration: const InputDecoration(
                          hintText: 'Add skill (e.g. React, Dart, ML)...',
                          hintStyle: TextStyle(color: AdminColors.textSecondary, fontSize: 13),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _addSkill,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    child: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _skills.map((s) {
                  return Chip(
                    backgroundColor: AdminColors.surface,
                    side: const BorderSide(color: AdminColors.border),
                    label: Text(s, style: const TextStyle(color: AdminColors.textPrimary, fontSize: 12)),
                    deleteIcon: const Icon(Icons.close, size: 14, color: AdminColors.textSecondary),
                    onDeleted: () => setState(() => _skills.remove(s)),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),
              _buildSectionHeader('Description & Links'),
              const SizedBox(height: 12),

              _buildTextField(
                label: 'About this Opportunity *',
                controller: _aboutController,
                hint: 'Provide detailed overview, rounds, judging criteria...',
                maxLines: 4,
                validator: (v) => v == null || v.trim().isEmpty ? 'About description is required' : null,
              ),
              const SizedBox(height: 14),

              _buildTextField(
                label: 'Official Webpage / Source URL',
                controller: _officialSourceController,
                hint: 'https://...',
              ),
              const SizedBox(height: 14),

              _buildTextField(
                label: 'Application / Registration Link *',
                controller: _applyUrlController,
                hint: 'https://unstop.com/hackathons/...',
                validator: (v) => v == null || v.trim().isEmpty ? 'Apply URL is required' : null,
              ),

              const SizedBox(height: 24),

              // Publish State Toggle
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AdminColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AdminColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _publishImmediately
                            ? AdminColors.success.withValues(alpha: 0.15)
                            : AdminColors.warning.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _publishImmediately ? Icons.public_rounded : Icons.drafts_rounded,
                        color: _publishImmediately ? AdminColors.success : AdminColors.warning,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _publishImmediately ? 'Publish Immediately' : 'Save as Draft',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AdminColors.textPrimary,
                            ),
                          ),
                          Text(
                            _publishImmediately
                                ? 'Visible instantly to all students in the app'
                                : 'Hidden from students until manually published',
                            style: const TextStyle(fontSize: 11, color: AdminColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _publishImmediately,
                      onChanged: (val) => setState(() => _publishImmediately = val),
                      activeColor: AdminColors.primary,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Save Button
              GestureDetector(
                onTap: _isSaving ? null : _saveOpportunity,
                child: Container(
                  width: double.infinity,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: AppColors.sunsetCtaGradient,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                          )
                        : Text(
                            _publishImmediately ? 'Publish Opportunity' : 'Save Draft',
                            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w900,
        color: context.textPrimaryColor,
        letterSpacing: -0.3,
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: context.textSecondaryColor),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
          ),
          child: TextFormField(
            controller: controller,
            maxLines: maxLines,
            validator: validator,
            style: TextStyle(color: context.textPrimaryColor, fontSize: 13.5),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: context.textMutedColor, fontSize: 13),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: context.textSecondaryColor),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              dropdownColor: isDark ? AppColors.darkCard : Colors.white,
              isExpanded: true,
              style: TextStyle(color: context.textPrimaryColor, fontSize: 13.5),
              icon: Icon(Icons.keyboard_arrow_down_rounded, color: context.textSecondaryColor),
              items: items,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
