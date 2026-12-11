import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/cc_button.dart';
import '../models/opportunity.dart';
import '../providers/opportunity_provider.dart';

class SubmitOpportunityScreen extends ConsumerStatefulWidget {
  const SubmitOpportunityScreen({super.key});

  @override
  ConsumerState<SubmitOpportunityScreen> createState() =>
      _SubmitOpportunityScreenState();
}

class _SubmitOpportunityScreenState
    extends ConsumerState<SubmitOpportunityScreen> {
  int _currentStep = 1;

  // Step 1 Controllers
  final _titleController = TextEditingController();
  OpportunityType _selectedType = OpportunityType.hackathon;
  final _organizerController = TextEditingController();
  final _summaryController = TextEditingController();

  // Step 2 Controllers
  final _aboutController = TextEditingController();
  final _eligibilityController =
      TextEditingController(text: 'Open to all college students');
  final _skillsController =
      TextEditingController(text: 'React, Python, Problem Solving');
  final _dateRangeController =
      TextEditingController(text: 'May 10 - May 12');
  final _deadlineController = TextEditingController(text: 'May 2');
  String _selectedMode = 'Online Mode';
  final _teamSizeController = TextEditingController(text: '2 - 4');
  final _prizeController = TextEditingController(text: '₹ 1,00,000 Prize Pool');

  // Step 3 Controllers
  final _sourceUrlController =
      TextEditingController(text: 'https://campusconnect.ai/events/sample');
  final _applyUrlController =
      TextEditingController(text: 'https://campusconnect.ai/apply/sample');
  bool _confirmedAccurate = true;

  @override
  void dispose() {
    _titleController.dispose;
    _organizerController.dispose;
    _summaryController.dispose;
    _aboutController.dispose;
    _eligibilityController.dispose;
    _skillsController.dispose;
    _dateRangeController.dispose;
    _deadlineController.dispose;
    _teamSizeController.dispose;
    _prizeController.dispose;
    _sourceUrlController.dispose;
    _applyUrlController.dispose;
    super.dispose();
  }

  Widget _buildStepIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildStepCircle(1, 'Details'),
          _buildStepLine(_currentStep >= 2),
          _buildStepCircle(2, 'Requirements'),
          _buildStepLine(_currentStep >= 3),
          _buildStepCircle(3, 'Review'),
        ],
      ),
    );
  }

  Widget _buildStepCircle(int step, String label) {
    final isActive = _currentStep == step;
    final isDone = _currentStep > step;

    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isDone || isActive ? AppColors.primary : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: isDone || isActive ? AppColors.primary : AppColors.border,
              width: 1.5,
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [],
          ),
          child: Center(
            child: isDone
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                : Text(
                    '$step',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isActive ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            color: isActive ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(bool isActive) {
    return Container(
      width: 48,
      height: 2,
      margin: const EdgeInsets.only(bottom: 16, left: 6, right: 6),
      color: isActive ? AppColors.primary : AppColors.border,
    );
  }

  void _handleSubmit() {
    if (!_confirmedAccurate) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please verify that the details provided are accurate.')),
      );
      return;
    }

    final skills = _skillsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    ref.read(opportunityProvider.notifier).addOpportunity(
          title: _titleController.text.trim().isEmpty
              ? 'Campus Innovation Challenge'
              : _titleController.text.trim(),
          summary: _summaryController.text.trim().isEmpty
              ? null
              : _summaryController.text.trim(),
          type: _selectedType,
          organizer: _organizerController.text.trim().isEmpty
              ? 'College Tech Society'
              : _organizerController.text.trim(),
          organizerType: 'College & Student Club',
          dateRange: _dateRangeController.text.trim(),
          deadline: _deadlineController.text.trim(),
          mode: _selectedMode,
          teamSize: _teamSizeController.text.trim(),
          prize: _prizeController.text.trim(),
          requiredSkills: skills.isEmpty ? ['Coding', 'Design'] : skills,
          about: _aboutController.text.trim().isEmpty
              ? _summaryController.text.trim()
              : _aboutController.text.trim(),
          eligibility: _eligibilityController.text.trim(),
          officialSource: _sourceUrlController.text.trim(),
          applyUrl: _applyUrlController.text.trim(),
        );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: AppColors.success),
            SizedBox(width: 8),
            Text('Submitted for Review', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ],
        ),
        content: const Text(
          'Your opportunity has been queued for Administrator verification. Once approved, it will be visible to all campus students.',
          style: TextStyle(fontSize: 13.5, height: 1.45, color: AppColors.textSecondary),
        ),
        actions: [
          CCButton(
            text: 'View Admin Queue',
            variant: CCButtonVariant.secondary,
            onPressed: () {
              Navigator.pop(ctx);
              context.go('/admin');
            },
          ),
          CCButton(
            text: 'Return to Home',
            variant: CCButtonVariant.primary,
            onPressed: () {
              Navigator.pop(ctx);
              context.go('/home');
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.bg,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: context.textPrimaryColor),
          onPressed: () {
            if (_currentStep > 1) {
              setState(() => _currentStep--);
            } else {
              context.pop();
            }
          },
        ),
        title: Text(
          'Submit Opportunity',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.textPrimaryColor,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildStepIndicator(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_currentStep == 1) ...[
                      // Step 1: Basic Information (Matching Reference Artboard 10)
                      Text(
                        'Basic Information',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimaryColor,
                        ),
                      ),
                      const SizedBox(height: 16),

                      const Text('Opportunity Title *',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _titleController,
                        decoration: const InputDecoration(hintText: 'Enter title'),
                      ),

                      const SizedBox(height: 16),

                      const Text('Opportunity Type *',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<OpportunityType>(
                        initialValue: _selectedType,
                        items: OpportunityType.values.map((t) {
                          return DropdownMenuItem(value: t, child: Text(t.label));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedType = val);
                        },
                        decoration: const InputDecoration(),
                      ),

                      const SizedBox(height: 16),

                      const Text('Organizer Name *',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _organizerController,
                        decoration: const InputDecoration(hintText: 'Enter organizer name'),
                      ),

                      const SizedBox(height: 16),

                      const Text('Short Summary *',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _summaryController,
                        maxLines: 4,
                        decoration: const InputDecoration(hintText: 'Brief summary (max 200 characters)'),
                      ),

                      const SizedBox(height: 24),

                      CCButton(
                        text: 'Next',
                        width: double.infinity,
                        onPressed: () {
                          if (_titleController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please enter opportunity title')),
                            );
                            return;
                          }
                          setState(() => _currentStep = 2);
                        },
                      ),
                    ] else if (_currentStep == 2) ...[
                      // Step 2: Requirements
                      const Text(
                        'Requirements & Logistics',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 16),

                      const Text('Full Description',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _aboutController,
                        maxLines: 3,
                        decoration: const InputDecoration(hintText: 'Detailed opportunity overview'),
                      ),

                      const SizedBox(height: 14),

                      const Text('Eligibility Criteria',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _eligibilityController,
                        decoration: const InputDecoration(hintText: 'e.g. Open to 2nd & 3rd year students'),
                      ),

                      const SizedBox(height: 14),

                      const Text('Required Skills (comma separated)',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _skillsController,
                        decoration: const InputDecoration(hintText: 'React, Python, Problem Solving'),
                      ),

                      const SizedBox(height: 14),

                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Date Range',
                                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _dateRangeController,
                                  decoration: const InputDecoration(hintText: 'Apr 12 - Apr 14'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Deadline',
                                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _deadlineController,
                                  decoration: const InputDecoration(hintText: 'Apr 5'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Event Mode',
                                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                                const SizedBox(height: 6),
                                DropdownButtonFormField<String>(
                                  initialValue: _selectedMode,
                                  items: ['Online Mode', 'Hybrid', 'On Campus'].map((m) {
                                    return DropdownMenuItem(value: m, child: Text(m));
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) setState(() => _selectedMode = val);
                                  },
                                  decoration: const InputDecoration(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Team Size',
                                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _teamSizeController,
                                  decoration: const InputDecoration(hintText: '2 - 4'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      const Text('Prize / Stipend',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _prizeController,
                        decoration: const InputDecoration(hintText: '₹ 2,00,000 Prize Pool'),
                      ),

                      const SizedBox(height: 24),

                      Row(
                        children: [
                          Expanded(
                            child: CCButton(
                              text: 'Back',
                              variant: CCButtonVariant.outline,
                              onPressed: () => setState(() => _currentStep = 1),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CCButton(
                              text: 'Next',
                              variant: CCButtonVariant.primary,
                              onPressed: () => setState(() => _currentStep = 3),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      // Step 3: Review & Source Verification
                      const Text(
                        'Review & Source Verification',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 16),

                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border, width: 1),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _titleController.text.isEmpty
                                  ? 'Campus Innovation Challenge'
                                  : _titleController.text,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_selectedType.label}  •  ${_organizerController.text.isEmpty ? "Organizer" : _organizerController.text}',
                              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                            ),
                            const Divider(color: AppColors.divider, height: 20),
                            Text(
                              _summaryController.text.isEmpty
                                  ? 'Students will build high impact projects.'
                                  : _summaryController.text,
                              style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      const Text('Official Source URL *',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _sourceUrlController,
                        decoration: const InputDecoration(hintText: 'https://organization.org/event'),
                      ),

                      const SizedBox(height: 14),

                      const Text('Application Portal URL *',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _applyUrlController,
                        decoration: const InputDecoration(hintText: 'https://organization.org/apply'),
                      ),

                      const SizedBox(height: 16),

                      CheckboxListTile(
                        value: _confirmedAccurate,
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppColors.primary,
                        title: const Text(
                          'I confirm that this opportunity information is accurate and verified by the organizer.',
                          style: TextStyle(fontSize: 12, color: AppColors.textPrimary),
                        ),
                        onChanged: (val) {
                          if (val != null) setState(() => _confirmedAccurate = val);
                        },
                      ),

                      const SizedBox(height: 24),

                      Row(
                        children: [
                          Expanded(
                            child: CCButton(
                              text: 'Back',
                              variant: CCButtonVariant.outline,
                              onPressed: () => setState(() => _currentStep = 2),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CCButton(
                              text: 'Submit for Review',
                              variant: CCButtonVariant.primary,
                              onPressed: _handleSubmit,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
