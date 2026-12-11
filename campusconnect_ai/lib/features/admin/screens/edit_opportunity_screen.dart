import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../opportunities/models/opportunity.dart';
import '../../opportunities/providers/opportunity_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../providers/admin_provider.dart';
import '../theme/admin_colors.dart';

class EditOpportunityScreen extends ConsumerStatefulWidget {
  final String opportunityId;

  const EditOpportunityScreen({super.key, required this.opportunityId});

  @override
  ConsumerState<EditOpportunityScreen> createState() => _EditOpportunityScreenState();
}

class _EditOpportunityScreenState extends ConsumerState<EditOpportunityScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _organizerController;
  late TextEditingController _organizerTypeController;
  late TextEditingController _dateRangeController;
  late TextEditingController _deadlineController;
  late TextEditingController _cityController;
  late TextEditingController _teamSizeController;
  late TextEditingController _prizeController;
  late TextEditingController _stipendController;
  late TextEditingController _feeController;
  late TextEditingController _aboutController;
  late TextEditingController _eligibilityController;
  late TextEditingController _officialSourceController;
  late TextEditingController _applyUrlController;
  final TextEditingController _skillInputController = TextEditingController();

  late OpportunityType _selectedType;
  late String _selectedMode;
  late List<String> _skills;
  late String _reviewStatus;
  bool _isInitialized = false;
  bool _isSaving = false;

  void _initFields(Opportunity opp) {
    if (_isInitialized) return;
    _titleController = TextEditingController(text: opp.title);
    _organizerController = TextEditingController(text: opp.organizer);
    _organizerTypeController = TextEditingController(text: opp.organizerType);
    _dateRangeController = TextEditingController(text: opp.dateRange);
    _deadlineController = TextEditingController(text: opp.deadline);
    _cityController = TextEditingController(text: opp.city ?? '');
    _teamSizeController = TextEditingController(text: opp.teamSize);
    _prizeController = TextEditingController(text: opp.prize ?? '');
    _stipendController = TextEditingController(text: opp.stipend ?? '');
    _feeController = TextEditingController(text: opp.participationFee);
    _aboutController = TextEditingController(text: opp.about);
    _eligibilityController = TextEditingController(text: opp.eligibility);
    _officialSourceController = TextEditingController(text: opp.officialSource);
    _applyUrlController = TextEditingController(text: opp.applyUrl);

    _selectedType = opp.type;
    _selectedMode = opp.mode;
    _skills = List<String>.from(opp.requiredSkills);
    _reviewStatus = opp.reviewStatus;
    _isInitialized = true;
  }

  @override
  void dispose() {
    if (_isInitialized) {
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
    }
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

  void _saveChanges(Opportunity original) {
    if (!_formKey.currentState!.validate()) return;
    if (_skills.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one required skill')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final updated = original.copyWith(
      title: _titleController.text.trim(),
      type: _selectedType,
      organizer: _organizerController.text.trim(),
      organizerType: _organizerTypeController.text.trim(),
      dateRange: _dateRangeController.text.trim(),
      deadline: _deadlineController.text.trim(),
      mode: _selectedMode,
      city: _cityController.text.trim().isEmpty ? null : _cityController.text.trim(),
      teamSize: _teamSizeController.text.trim(),
      prize: _prizeController.text.trim().isEmpty ? null : _prizeController.text.trim(),
      stipend: _stipendController.text.trim().isEmpty ? null : _stipendController.text.trim(),
      participationFee: _feeController.text.trim(),
      requiredSkills: _skills,
      about: _aboutController.text.trim(),
      eligibility: _eligibilityController.text.trim(),
      officialSource: _officialSourceController.text.trim(),
      applyUrl: _applyUrlController.text.trim(),
      reviewStatus: _reviewStatus,
    );

    ref.read(opportunityProvider.notifier).updateOpportunity(updated);

    ref.read(adminProvider.notifier).logAdminAction(
      action: 'Updated Opportunity',
      target: updated.title,
      details: 'Status: ${_reviewStatus.toUpperCase()}, Skills: ${_skills.length}',
      category: 'Opportunity',
    );

    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opportunity updated successfully!')),
    );

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final oppState = ref.watch(opportunityProvider);
    final opp = oppState.allOpportunities.where((o) => o.id == widget.opportunityId).firstOrNull;

    if (opp == null) {
      return Scaffold(
        backgroundColor: context.bg,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded, color: context.textPrimaryColor, size: 20),
            onPressed: () => context.pop(),
          ),
          title: Text('Edit Opportunity', style: TextStyle(color: context.textPrimaryColor)),
        ),
        body: Center(
          child: Text('Opportunity not found', style: TextStyle(color: context.textSecondaryColor)),
        ),
      );
    }

    _initFields(opp);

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
          'Edit Opportunity',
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
              // Status selector card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AdminColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AdminColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.tune_rounded, color: AdminColors.primary, size: 20),
                    const SizedBox(width: 10),
                    const Text(
                      'Listing Status:',
                      style: TextStyle(color: AdminColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const Spacer(),
                    DropdownButton<String>(
                      value: _reviewStatus,
                      dropdownColor: AdminColors.surface,
                      underline: const SizedBox(),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      items: const [
                        DropdownMenuItem(
                          value: 'approved',
                          child: Text('Published', style: TextStyle(color: AdminColors.success)),
                        ),
                        DropdownMenuItem(
                          value: 'pending',
                          child: Text('Pending Approval', style: TextStyle(color: AdminColors.warning)),
                        ),
                        DropdownMenuItem(
                          value: 'draft',
                          child: Text('Draft', style: TextStyle(color: AdminColors.info)),
                        ),
                        DropdownMenuItem(
                          value: 'archived',
                          child: Text('Archived', style: TextStyle(color: AdminColors.textSecondary)),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _reviewStatus = val);
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              _buildSectionHeader('Opportunity Essentials'),
              const SizedBox(height: 12),

              _buildTextField(
                label: 'Title *',
                controller: _titleController,
                hint: 'Opportunity Title',
                validator: (v) => v == null || v.trim().isEmpty ? 'Title is required' : null,
              ),
              const SizedBox(height: 14),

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

              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      label: 'Organizer Name *',
                      controller: _organizerController,
                      hint: 'Organizer',
                      validator: (v) => v == null || v.trim().isEmpty ? 'Organizer is required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      label: 'Organizer Type',
                      controller: _organizerTypeController,
                      hint: 'Enterprise, College Club',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      label: 'Event Dates',
                      controller: _dateRangeController,
                      hint: 'Date Range',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      label: 'Deadline *',
                      controller: _deadlineController,
                      hint: 'Deadline',
                      validator: (v) => v == null || v.trim().isEmpty ? 'Deadline is required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      label: 'Team Size',
                      controller: _teamSizeController,
                      hint: 'Team Size',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      label: 'City / Campus',
                      controller: _cityController,
                      hint: 'City',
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
                      hint: 'Prize',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      label: 'Stipend',
                      controller: _stipendController,
                      hint: 'Stipend',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              _buildTextField(
                label: 'Participation Fee',
                controller: _feeController,
                hint: 'Fee',
              ),
              const SizedBox(height: 14),

              _buildTextField(
                label: 'Eligibility Criteria',
                controller: _eligibilityController,
                hint: 'Eligibility',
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
                          hintText: 'Add skill tag...',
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
                hint: 'About details',
                maxLines: 4,
                validator: (v) => v == null || v.trim().isEmpty ? 'About is required' : null,
              ),
              const SizedBox(height: 14),

              _buildTextField(
                label: 'Official Webpage / Source URL',
                controller: _officialSourceController,
                hint: 'https://...',
              ),
              const SizedBox(height: 14),

              _buildTextField(
                label: 'Application Link *',
                controller: _applyUrlController,
                hint: 'https://...',
                validator: (v) => v == null || v.trim().isEmpty ? 'Apply URL is required' : null,
              ),

              const SizedBox(height: 28),

              // Save Button
              GestureDetector(
                onTap: _isSaving ? null : () => _saveChanges(opp),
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
                        : const Text(
                            'Save Changes',
                            style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900),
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
