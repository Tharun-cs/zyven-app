import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../opportunities/models/opportunity.dart';
import '../../opportunities/providers/opportunity_provider.dart';
import '../../teams/providers/team_provider.dart';
import '../providers/admin_provider.dart';
import '../theme/admin_colors.dart';

class AdminAnalyticsScreen extends ConsumerWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final oppState = ref.watch(opportunityProvider);
    final adminState = ref.watch(adminProvider);

    final totalOpps = oppState.allOpportunities.length;
    final publishedOpps = oppState.allOpportunities.where((o) => o.reviewStatus == 'approved').length;
    final pendingOpps = oppState.allOpportunities.where((o) => o.reviewStatus == 'pending').length;
    final totalStudents = adminState.students.length;
    final activeTeams = ref.watch(teamProvider).teams.length;

    // Opportunities by category
    final categoryCounts = <OpportunityType, int>{};
    for (final type in OpportunityType.values) {
      categoryCounts[type] = oppState.allOpportunities.where((o) => o.type == type).length;
    }

    // Mode distribution
    final onlineCount = oppState.allOpportunities.where((o) => o.mode.toLowerCase().contains('online')).length;
    final hybridCount = oppState.allOpportunities.where((o) => o.mode.toLowerCase().contains('hybrid')).length;
    final onCampusCount = oppState.allOpportunities.where((o) => o.mode.toLowerCase().contains('campus')).length;

    // Skill frequency
    final skillFrequency = <String, int>{};
    for (final opp in oppState.allOpportunities) {
      for (final skill in opp.requiredSkills) {
        skillFrequency[skill] = (skillFrequency[skill] ?? 0) + 1;
      }
    }
    final sortedSkills = skillFrequency.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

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
          'Platform Analytics',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AdminColors.textPrimary),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top KPI Overview Cards
            Row(
              children: [
                Expanded(child: _buildMetricTile('Total Listings', '$totalOpps', '+12% this mo', AdminColors.primary)),
                const SizedBox(width: 10),
                Expanded(child: _buildMetricTile('Published', '$publishedOpps', 'Live on feed', AdminColors.success)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _buildMetricTile('Total Students', '$totalStudents', 'Registered', AdminColors.info)),
                const SizedBox(width: 10),
                Expanded(child: _buildMetricTile('Active Teams', '$activeTeams', 'Collaborating', AdminColors.purple)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _buildMetricTile('Pending Approvals', '$pendingOpps', 'Action needed', AdminColors.warning)),
                const SizedBox(width: 10),
                Expanded(child: _buildMetricTile('Pending Reports', '${adminState.pendingReportsCount}', 'Moderation queue', AdminColors.error)),
              ],
            ),

            const SizedBox(height: 24),

            // Category Breakdown Section
            const Text(
              'Distribution by Category',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AdminColors.textPrimary),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AdminColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AdminColors.border),
              ),
              child: Column(
                children: OpportunityType.values.map((type) {
                  final count = categoryCounts[type] ?? 0;
                  final percentage = totalOpps > 0 ? (count / totalOpps) : 0.0;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(type.label, style: const TextStyle(fontSize: 12, color: AdminColors.textPrimary, fontWeight: FontWeight.w600)),
                            Text('$count (${(percentage * 100).toStringAsFixed(0)}%)', style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: percentage,
                            minHeight: 6,
                            backgroundColor: AdminColors.surface,
                            valueColor: const AlwaysStoppedAnimation<Color>(AdminColors.primary),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // Mode & Modality
            const Text(
              'Event Modality',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AdminColors.textPrimary),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildModeCard('Online', onlineCount, totalOpps, Icons.wifi_rounded, AdminColors.info),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildModeCard('Hybrid', hybridCount, totalOpps, Icons.autorenew_rounded, AdminColors.warning),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildModeCard('On Campus', onCampusCount, totalOpps, Icons.school_outlined, AdminColors.success),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Top In-Demand Skills
            const Text(
              'Top In-Demand Student Skills',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AdminColors.textPrimary),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AdminColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AdminColors.border),
              ),
              child: Column(
                children: sortedSkills.take(6).map((entry) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(color: AdminColors.primary, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 8),
                            Text(entry.key, style: const TextStyle(fontSize: 13, color: AdminColors.textPrimary, fontWeight: FontWeight.w600)),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AdminColors.surface,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text('${entry.value} listings', style: const TextStyle(fontSize: 11, color: AdminColors.secondaryOrange)),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // Automated Sync Status & History
            const Text(
              'Automated Synchronization & API Status',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AdminColors.textPrimary),
            ),
            const SizedBox(height: 12),
            _buildSyncSection(adminState),

            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  Widget _buildSyncSection(AdminState adminState) {
    final sources = adminState.syncMetadata?['sourcesStatus'] as Map<String, dynamic>?;
    final lastSuccess = adminState.syncMetadata?['lastSuccessfulSyncAt'];
    final lastSuccessLabel = lastSuccess is Timestamp
        ? lastSuccess.toDate().toLocal().toString().substring(0, 16)
        : (lastSuccess?.toString() ?? 'Not yet synced');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Last Successful Sync',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AdminColors.textSecondary),
              ),
              Text(
                lastSuccessLabel,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AdminColors.primary),
              ),
            ],
          ),
          if (sources != null && sources.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...sources.entries.map((e) {
              final info = e.value is Map<String, dynamic>
                  ? e.value as Map<String, dynamic>
                  : <String, dynamic>{};
              final status = (info['status'] as String? ?? 'unknown').toLowerCase();
              final fetched = info['fetched'] ?? 0;
              final color = status == 'success'
                  ? AdminColors.success
                  : (status == 'skipped' ? AdminColors.warning : AdminColors.error);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(e.key, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AdminColors.textPrimary)),
                    Text('$status • $fetched items', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: color)),
                  ],
                ),
              );
            }),
          ],
          if (adminState.syncLogs.isNotEmpty) ...[
            const Divider(height: 20),
            const Text(
              'Recent Sync Runs',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AdminColors.textSecondary),
            ),
            const SizedBox(height: 8),
            ...adminState.syncLogs.take(5).map((log) {
              final inserted = log['insertedCount'] ?? 0;
              final updated = log['updatedCount'] ?? 0;
              final expired = log['expiredMarkedCount'] ?? 0;
              final dups = log['skippedDuplicates'] ?? 0;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(
                  '${log['id']} • +$inserted new, ~$updated upd, -$expired exp, $dups dup',
                  style: const TextStyle(fontSize: 11.5, color: AdminColors.textSecondary),
                ),
              );
            }),
          ] else if (sources == null) ...[
            const SizedBox(height: 8),
            const Text(
              'Run GitHub Actions or sync/sync_opportunities.py to populate live sync history.',
              style: TextStyle(fontSize: 12, color: AdminColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricTile(String title, String value, String subtitle, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AdminColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 11, color: AdminColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildModeCard(String title, int count, int total, IconData icon, Color color) {
    final pct = total > 0 ? ((count / total) * 100).toStringAsFixed(0) : '0';
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AdminColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontSize: 11, color: AdminColors.textSecondary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text('$pct%', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AdminColors.textPrimary)),
          Text('$count total', style: const TextStyle(fontSize: 10, color: AdminColors.textSecondary)),
        ],
      ),
    );
  }
}
