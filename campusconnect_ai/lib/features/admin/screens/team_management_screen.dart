import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../teams/models/team.dart';
import '../../teams/providers/team_provider.dart';
import '../providers/admin_provider.dart';

class TeamManagementScreen extends ConsumerStatefulWidget {
  const TeamManagementScreen({super.key});

  @override
  ConsumerState<TeamManagementScreen> createState() => _TeamManagementScreenState();
}

class _TeamManagementScreenState extends ConsumerState<TeamManagementScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _disbandTeam(Team team) {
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
          'Disband Team?',
          style: TextStyle(color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary, fontWeight: FontWeight.w900),
        ),
        content: Text(
          'Are you sure you want to disband "${team.name}"? Members will be removed and pod closed.',
          style: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(teamProvider.notifier).disbandTeam(team.id);
              ref.read(adminProvider.notifier).logAdminAction(
                action: 'Disbanded Team',
                target: team.name,
                details: 'Target: ${team.targetOpportunity}',
                category: 'Moderation',
              );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Disbanded "${team.name}"'),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Disband'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allTeams = ref.watch(teamProvider).teams;

    final filtered = allTeams.where((t) {
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return t.name.toLowerCase().contains(q) ||
            t.targetOpportunity.toLowerCase().contains(q) ||
            t.leaderName.toLowerCase().contains(q) ||
            t.requiredSkills.any((s) => s.toLowerCase().contains(q));
      }
      return true;
    }).toList();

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
          'Team Management',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: context.textPrimaryColor),
        ),
      ),
      body: Column(
        children: [
          // Search Field
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.border,
                  width: 1.1,
                ),
                boxShadow: isDark
                    ? null
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                style: TextStyle(color: context.textPrimaryColor, fontSize: 13.5),
                decoration: InputDecoration(
                  hintText: 'Search team, opportunity, or leader...',
                  hintStyle: TextStyle(color: context.textMutedColor, fontSize: 13),
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary, size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.close_rounded, color: context.textMutedColor, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                ),
              ),
            ),
          ),

          // Count Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${filtered.length} Active Teams on Platform',
                  style: TextStyle(fontSize: 12, color: context.textSecondaryColor, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),

          // Teams List
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.groups_outlined, color: context.textMutedColor, size: 36),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No active teams found',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.textPrimaryColor),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final team = filtered[index];
                      return _buildTeamCard(team, isDark);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamCard(Team team, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border, width: 1.1),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Category & Capacity
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.pastelOrangeBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  team.category.toUpperCase(),
                  style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: AppColors.primary, letterSpacing: 0.5),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.group_outlined, size: 12, color: context.textSecondaryColor),
                    const SizedBox(width: 4),
                    Text(
                      '${team.currentMembers}/${team.maxMembers} Members',
                      style: TextStyle(fontSize: 11, color: context.textPrimaryColor, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Team Name
          Text(
            team.name,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: context.textPrimaryColor, letterSpacing: -0.2),
          ),
          const SizedBox(height: 4),

          // Target Opp
          Row(
            children: [
              const Icon(Icons.flag_outlined, size: 13, color: AppColors.primary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  team.targetOpportunity,
                  style: TextStyle(fontSize: 12, color: context.textSecondaryColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),

          // Leader
          Row(
            children: [
              Icon(Icons.person_outline_rounded, size: 13, color: context.textMutedColor),
              const SizedBox(width: 4),
              Text(
                'Leader: ${team.leaderName}',
                style: TextStyle(fontSize: 11.5, color: context.textMutedColor),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Required Skills
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: team.requiredSkills.map((s) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(s, style: TextStyle(fontSize: 10.5, color: context.textSecondaryColor, fontWeight: FontWeight.w600)),
              );
            }).toList(),
          ),

          const SizedBox(height: 12),
          Divider(color: isDark ? AppColors.darkBorder : AppColors.border, height: 1),
          const SizedBox(height: 8),

          // Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: () => _disbandTeam(team),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.pastelPinkBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.group_remove_outlined, size: 13, color: Color(0xFFDC2626)),
                      SizedBox(width: 4),
                      Text('Disband Team', style: TextStyle(color: Color(0xFFDC2626), fontSize: 11.5, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
