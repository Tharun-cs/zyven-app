import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/cc_button.dart';
import '../providers/team_provider.dart';

class CreateTeamScreen extends ConsumerStatefulWidget {
  const CreateTeamScreen({super.key});

  @override
  ConsumerState<CreateTeamScreen> createState() => _CreateTeamScreenState();
}

class _CreateTeamScreenState extends ConsumerState<CreateTeamScreen> {
  final _nameController = TextEditingController();
  final _opportunityController =
      TextEditingController(text: 'Campus Innovation Hackathon 2026');
  final _descriptionController = TextEditingController();
  final _skillsController = TextEditingController();
  String _selectedCategory = 'Hackathons';
  int _maxMembers = 4;
  int _neededCount = 2;

  @override
  void dispose() {
    _nameController.dispose();
    _opportunityController.dispose();
    _descriptionController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  void _submitTeam() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a team name'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final skills = _skillsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    ref.read(teamProvider.notifier).createTeam(
          name: _nameController.text.trim(),
          category: _selectedCategory,
          targetOpportunity: _opportunityController.text.trim(),
          maxMembers: _maxMembers,
          neededCount: _neededCount,
          requiredSkills:
              skills.isEmpty ? ['Problem Solving', 'Coding'] : skills,
          description: _descriptionController.text.trim(),
        );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Team created successfully! 🚀'),
        backgroundColor: AppColors.primary,
        duration: Duration(seconds: 2),
      ),
    );
    context.pop();
  }

  Widget _buildFieldCard({
    required String label,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: context.textPrimaryColor,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.isDark ? AppColors.darkBorder : const Color(0xFFEFE8DD),
              width: 1.2,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: child,
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.bg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: context.textPrimaryColor,
          ),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        title: Text(
          'Create a Team',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: context.textPrimaryColor,
            letterSpacing: -0.3,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFieldCard(
                label: 'Team Name',
                child: TextField(
                  controller: _nameController,
                  textAlignVertical: TextAlignVertical.center,
                  decoration: const InputDecoration(
                    hintText: 'e.g. NextGen Innovators',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),

              _buildFieldCard(
                label: 'Category',
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategory,
                    isExpanded: true,
                    items: ['Hackathons', 'Projects', 'Competitions', 'Internship']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCategory = val);
                    },
                  ),
                ),
              ),

              _buildFieldCard(
                label: 'Target Opportunity / Event',
                child: TextField(
                  controller: _opportunityController,
                  textAlignVertical: TextAlignVertical.center,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Campus Innovation Hackathon 2026',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),

              Row(
                children: [
                  Expanded(
                    child: _buildFieldCard(
                      label: 'Max Members',
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _maxMembers,
                          isExpanded: true,
                          items: [2, 3, 4, 5, 6]
                              .map((m) =>
                                  DropdownMenuItem(value: m, child: Text('$m members')))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _maxMembers = val);
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildFieldCard(
                      label: 'Spots Needed',
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _neededCount,
                          isExpanded: true,
                          items: [1, 2, 3, 4, 5]
                              .map((n) =>
                                  DropdownMenuItem(value: n, child: Text('$n needed')))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _neededCount = val);
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              _buildFieldCard(
                label: 'Required Skills (comma separated)',
                child: TextField(
                  controller: _skillsController,
                  textAlignVertical: TextAlignVertical.center,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Flutter, Firebase, UI/UX',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),

              _buildFieldCard(
                label: 'Team Description & Goal',
                child: TextField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText:
                        'What are you aiming to build? What roles are you seeking?',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              CCButton(
                text: 'Create Team 🚀',
                width: double.infinity,
                variant: CCButtonVariant.primary,
                height: 50,
                borderRadius: 16,
                onPressed: _submitTeam,
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
