import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/cc_button.dart';
import '../models/team.dart';
import '../providers/team_provider.dart';

class FindTeamScreen extends ConsumerStatefulWidget {
  const FindTeamScreen({super.key});

  @override
  ConsumerState<FindTeamScreen> createState() => _FindTeamScreenState();
}

class _FindTeamScreenState extends ConsumerState<FindTeamScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  static const List<String> _categories = [
    'All',
    'Hackathons',
    'Projects',
    'Competitions',
  ];

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _shareTeam(Team team) {
    final link = 'https://campusconnect.ai/teams/${team.id}';
    final target = team.targetOpportunity.isNotEmpty
        ? team.targetOpportunity
        : 'Campus Innovation Sprint';
    final needed = team.neededCount > 0
        ? '${team.neededCount} spots left'
        : 'Looking for teammates';
    final skills = team.requiredSkills.isNotEmpty
        ? team.requiredSkills.join(', ')
        : 'Passionate builders';

    final shareText = '''🚀 Join my team "${team.name}" on CampusConnect AI!

🎯 Target Event: $target
📂 Category: ${team.category}
👥 Team: ${team.currentMembers}/${team.maxMembers} members ($needed)
🛠️ Required Skills: $skills
💡 Project: ${team.description.isNotEmpty ? team.description : "Building innovative solutions together."}

👉 Click the link to view team details & send a join request:
$link''';

    Share.share(
      shareText,
      subject: 'Invitation to join "${team.name}" on CampusConnect AI',
    );
  }

  void _showTeamDetailsModal(BuildContext context, WidgetRef ref, Team team) {
    final teamNotifier = ref.read(teamProvider.notifier);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 24,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          padding: EdgeInsets.fromLTRB(
            24,
            14,
            24,
            MediaQuery.of(ctx).padding.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle pill
              Center(
                child: Container(
                  width: 44,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: context.isDark ? AppColors.darkBorder : const Color(0xFFE2D9CF),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title and category
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary,
                          AppColors.primary.withValues(alpha: 0.8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.groups_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          team.name,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: context.textPrimaryColor,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF2EB),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                team.category,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFEA580C),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${team.currentMembers}/${team.maxMembers} members',
                              style: TextStyle(
                                fontSize: 13,
                                color: context.textSecondaryColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Target Opportunity
              if (team.targetOpportunity.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: context.isDark ? AppColors.darkSurfaceMuted : const Color(0xFFF7F3EB),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: context.isDark ? AppColors.darkBorder : const Color(0xFFEFE8DD),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.stars_rounded, size: 20, color: Color(0xFFFD5E26)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          team.targetOpportunity,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Description
              Text(
                'About the Project',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                team.description.isNotEmpty
                    ? team.description
                    : 'Looking for enthusiastic teammates to collaborate and build high-impact solutions.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: context.textSecondaryColor,
                ),
              ),

              const SizedBox(height: 16),

              // Required Skills
              Text(
                'Required Skills',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: team.requiredSkills.map((s) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF2EB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFFDEC9)),
                    ),
                    child: Text(
                      s,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFEA580C),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

              // Team Members
              Text(
                'Team Members (${team.memberNames.length})',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimaryColor,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: team.memberNames.map((name) {
                  final isLeader = name == team.leaderName;
                  return Chip(
                    avatar: CircleAvatar(
                      backgroundColor: AppColors.primary,
                      child: Text(
                        name.isNotEmpty ? name[0] : '?',
                        style: const TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    label: Text(
                      isLeader ? '$name (Lead)' : name,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: isLeader ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                    backgroundColor: context.isDark ? AppColors.darkSurfaceMuted : const Color(0xFFF7F3EB),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),

              // Action buttons: Share + Request to Join
              Row(
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      side: const BorderSide(color: Color(0xFFE9E0D4), width: 1.2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      _shareTeam(team);
                    },
                    icon: const Icon(Icons.share_outlined, size: 20, color: Color(0xFFFD5E26)),
                    label: const Text(
                      'Share',
                      style: TextStyle(
                        color: Color(0xFFFD5E26),
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: team.hasRequestedToJoin
                              ? const Color(0xFF10B981)
                              : const Color(0xFFFD5E26),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: team.isMember
                            ? null
                            : () {
                                teamNotifier.toggleJoinRequest(team.id);
                                Navigator.of(ctx).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      team.hasRequestedToJoin
                                          ? 'Cancelled join request for ${team.name}'
                                          : 'Request sent to ${team.leaderName}! 🎉',
                                    ),
                                    backgroundColor: AppColors.primary,
                                  ),
                                );
                              },
                        child: Text(
                          team.hasRequestedToJoin
                              ? 'Requested to Join ✓'
                              : (team.isMember ? 'You are a Member' : 'Request to Join Team'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoryChip(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFFD5E26)
              : (context.isDark ? AppColors.darkCard : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFFFD5E26) : const Color(0xFFE9E0D4),
            width: 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFFD5E26).withValues(alpha: 0.28),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected
                ? Colors.white
                : (context.isDark ? AppColors.darkTextSecondary : const Color(0xFF4A5568)),
          ),
        ),
      ),
    );
  }

  Widget _buildTeamCard(BuildContext context, WidgetRef ref, Team team) {
    final teamNotifier = ref.read(teamProvider.notifier);

    return GestureDetector(
      onTap: () => _showTeamDetailsModal(context, ref, team),
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: context.isDark ? AppColors.darkBorder : const Color(0xFFEFE8DD),
            width: 1.2,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row: Team Icon, Title, Category Badge, Share Icon
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF2EB),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: const Color(0xFFFFDFC9), width: 1),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.groups_rounded,
                        color: Color(0xFFFD5E26),
                        size: 26,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          team.name,
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: context.textPrimaryColor,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF2EB),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                team.category,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFEA580C),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${team.currentMembers}/${team.maxMembers} members',
                              style: TextStyle(
                                fontSize: 12,
                                color: context.textSecondaryColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.share_outlined,
                      size: 22,
                      color: const Color(0xFFFD5E26),
                    ),
                    tooltip: 'Share via WhatsApp, Instagram, Email...',
                    onPressed: () => _shareTeam(team),
                  ),
                ],
              ),

              // Target opportunity tag
              if (team.targetOpportunity.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.flag_rounded, size: 15, color: Color(0xFFFD5E26)),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        team.targetOpportunity,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: context.textSecondaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              // Short description preview
              if (team.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  team.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: context.textSecondaryColor,
                  ),
                ),
              ],

              const SizedBox(height: 12),

              // Required Skills Chips in harmonious warm terracotta tags
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: team.requiredSkills.map((skill) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4ED),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFFE3D1)),
                    ),
                    child: Text(
                      skill,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFEA580C),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

              // Bottom Row: Member Avatars + spots badge + Join Button
              Row(
                children: [
                  SizedBox(
                    width: 58,
                    height: 28,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 0,
                          child: _buildMiniAvatar('A', const Color(0xFFFD5E26)),
                        ),
                        Positioned(
                          left: 16,
                          child: _buildMiniAvatar('P', const Color(0xFFFF8555)),
                        ),
                        if (team.currentMembers > 2)
                          Positioned(
                            left: 32,
                            child: _buildMiniAvatar('R', const Color(0xFF10B981)),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '🔥 ${team.neededCount} needed',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    height: 36,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: team.hasRequestedToJoin
                            ? const Color(0xFF10B981)
                            : (team.isMember ? const Color(0xFF94A3B8) : const Color(0xFFFD5E26)),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: team.isMember
                          ? null
                          : () {
                              teamNotifier.toggleJoinRequest(team.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    team.hasRequestedToJoin
                                        ? 'Cancelled request for ${team.name}'
                                        : 'Sent join request to ${team.leaderName}! 🎉',
                                  ),
                                  backgroundColor: AppColors.primary,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                      child: Text(
                        team.hasRequestedToJoin
                            ? 'Requested ✓'
                            : (team.isMember ? 'Joined' : 'Join Team'),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniAvatar(String initial, Color color) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: context.isDark ? AppColors.darkCard : Colors.white,
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          initial,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teamState = ref.watch(teamProvider);
    final teamNotifier = ref.read(teamProvider.notifier);
    final displayedTeams = teamState.filteredTeams;

    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sleek Header with Create Team Pill
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Find Your Team',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            color: context.textPrimaryColor,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Collaborate with peers & build winning projects',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: context.textSecondaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.push('/create-team'),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFD5E26), Color(0xFFFF7A45)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFD5E26).withValues(alpha: 0.32),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_rounded, color: Colors.white, size: 18),
                          SizedBox(width: 4),
                          Text(
                            'Create',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Search Bar Box with sleek proportions & active focus highlight
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 48,
                decoration: BoxDecoration(
                  color: context.isDark ? AppColors.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _searchFocusNode.hasFocus
                        ? const Color(0xFFFD5E26)
                        : (context.isDark ? AppColors.darkBorder : const Color(0xFFE5DCD2)),
                    width: _searchFocusNode.hasFocus ? 1.6 : 1.1,
                  ),
                  boxShadow: _searchFocusNode.hasFocus
                      ? [
                          BoxShadow(
                            color: const Color(0xFFFD5E26).withValues(alpha: 0.16),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search_rounded,
                      color: _searchFocusNode.hasFocus
                          ? const Color(0xFFFD5E26)
                          : (context.isDark ? AppColors.darkTextMuted : const Color(0xFF8C7E72)),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        textAlignVertical: TextAlignVertical.center,
                        textInputAction: TextInputAction.search,
                        onChanged: (val) {
                          teamNotifier.setSearchQuery(val);
                          setState(() {});
                        },
                        onSubmitted: (val) {
                          teamNotifier.setSearchQuery(val);
                          _searchFocusNode.unfocus();
                        },
                        style: TextStyle(
                          fontSize: 14,
                          color: context.textPrimaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search skills, team name, or event...',
                          hintStyle: TextStyle(
                            fontSize: 13.5,
                            color: context.isDark ? AppColors.darkTextMuted : const Color(0xFF9CA3AF),
                            fontWeight: FontWeight.w400,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    if (_searchController.text.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          teamNotifier.setSearchQuery('');
                          setState(() {});
                        },
                        behavior: HitTestBehavior.opaque,
                        child: SizedBox(
                          width: 36,
                          height: 36,
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: context.isDark
                                    ? AppColors.darkSurfaceMuted
                                    : const Color(0xFFF1EAE2),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.close_rounded,
                                size: 14,
                                color: context.textSecondaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Category filters
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: _categories.map((cat) {
                    final isSelected = teamState.selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildCategoryChip(
                        cat,
                        isSelected,
                        () => teamNotifier.setCategory(cat),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 20),

              // Teams List or Empty State
              if (displayedTeams.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: context.cardBg,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: context.isDark ? AppColors.darkBorder : const Color(0xFFEFE8DD),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFF2EB),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.groups_rounded,
                            size: 30,
                            color: Color(0xFFFD5E26),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'No teams found',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: context.textPrimaryColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Try searching for another skill or be the first to create one!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: context.textSecondaryColor,
                        ),
                      ),
                      const SizedBox(height: 18),
                      CCButton(
                        text: 'Create a Team',
                        variant: CCButtonVariant.primary,
                        height: 42,
                        borderRadius: 14,
                        onPressed: () => context.push('/create-team'),
                      ),
                    ],
                  ),
                )
              else
                ...displayedTeams.map((team) {
                  return _buildTeamCard(context, ref, team);
                }),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
