import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../models/activity_model.dart';
import '../providers/activity_provider.dart';

class RecordApplicationDialog extends ConsumerStatefulWidget {
  const RecordApplicationDialog({super.key});

  @override
  ConsumerState<RecordApplicationDialog> createState() =>
      _RecordApplicationDialogState();
}

class _RecordApplicationDialogState
    extends ConsumerState<RecordApplicationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _companyController = TextEditingController();
  final _deadlineController = TextEditingController();
  final _notesController = TextEditingController();
  final _urlController = TextEditingController();

  String _selectedCategory = 'Hackathons';
  ApplicationActivityStatus _selectedStatus = ApplicationActivityStatus.applied;

  final _categories = const [
    'Hackathons',
    'Internships',
    'Events',
    'Competitions',
    'Fellowships',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _companyController.dispose();
    _deadlineController.dispose();
    _notesController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      ref.read(activityProvider.notifier).recordNewApplication(
            title: _titleController.text.trim(),
            company: _companyController.text.trim(),
            category: _selectedCategory,
            status: _selectedStatus,
            deadline: _deadlineController.text.trim().isNotEmpty
                ? _deadlineController.text.trim()
                : null,
            notes: _notesController.text.trim().isNotEmpty
                ? _notesController.text.trim()
                : null,
            applyUrl: _urlController.text.trim().isNotEmpty
                ? _urlController.text.trim()
                : null,
          );

      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Application recorded successfully! 🎉'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      backgroundColor: isDark ? AppColors.darkCard : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurfaceMuted
                                  : AppColors.pastelOrangeBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.post_add_rounded,
                              color: AppColors.primary,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Record Application',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textSecondary,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Track an opportunity you applied to on an external portal (e.g. Unstop, LinkedIn, Company Portal).',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildLabel('Opportunity Title *', isDark),
                  TextFormField(
                    controller: _titleController,
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                      fontSize: 14,
                    ),
                    decoration: _inputDecoration(
                      hint: 'e.g. Flipkart GRiD 6.0',
                      isDark: isDark,
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),

                  _buildLabel('Company or Organizer *', isDark),
                  TextFormField(
                    controller: _companyController,
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                      fontSize: 14,
                    ),
                    decoration: _inputDecoration(
                      hint: 'e.g. Flipkart, Microsoft',
                      isDark: isDark,
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('Category', isDark),
                            DropdownButtonFormField<String>(
                              value: _selectedCategory,
                              dropdownColor: isDark
                                  ? AppColors.darkCard
                                  : Colors.white,
                              style: TextStyle(
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.textPrimary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: _inputDecoration(isDark: isDark),
                              items: _categories.map((c) {
                                return DropdownMenuItem(
                                  value: c,
                                  child: Text(c),
                                );
                              }).toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _selectedCategory = v);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('Status', isDark),
                            DropdownButtonFormField<ApplicationActivityStatus>(
                              value: _selectedStatus,
                              dropdownColor: isDark
                                  ? AppColors.darkCard
                                  : Colors.white,
                              style: TextStyle(
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.textPrimary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: _inputDecoration(isDark: isDark),
                              items: ApplicationActivityStatus.values.map((s) {
                                return DropdownMenuItem(
                                  value: s,
                                  child: Text(s.label),
                                );
                              }).toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _selectedStatus = v);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  _buildLabel('Deadline / Event Date', isDark),
                  TextFormField(
                    controller: _deadlineController,
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                      fontSize: 14,
                    ),
                    decoration: _inputDecoration(
                      hint: 'e.g. Dec 10, 2026',
                      isDark: isDark,
                      prefixIcon: Icons.calendar_today_rounded,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _buildLabel('Application URL (Optional)', isDark),
                  TextFormField(
                    controller: _urlController,
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                      fontSize: 14,
                    ),
                    decoration: _inputDecoration(
                      hint: 'https://...',
                      isDark: isDark,
                      prefixIcon: Icons.link_rounded,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _buildLabel('Notes / Reminders', isDark),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 2,
                    style: TextStyle(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                      fontSize: 14,
                    ),
                    decoration: _inputDecoration(
                      hint: 'e.g. Submitted resume v3, team leader Arjun.',
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _submit,
                      child: const Text(
                        'Save Application',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    String? hint,
    required bool isDark,
    IconData? prefixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: prefixIcon != null
          ? Icon(
              prefixIcon,
              size: 18,
              color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
            )
          : null,
      hintStyle: TextStyle(
        fontSize: 13,
        color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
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
    );
  }
}
