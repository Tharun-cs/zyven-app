import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../opportunities/models/opportunity.dart';
import '../../opportunities/providers/opportunity_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../providers/admin_provider.dart';
import '../theme/admin_colors.dart';

class OpportunityDetailsAdminScreen extends ConsumerWidget {
  final String opportunityId;

  const OpportunityDetailsAdminScreen({super.key, required this.opportunityId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final oppState = ref.watch(opportunityProvider);
    final oppNotifier = ref.read(opportunityProvider.notifier);
    final opp = oppState.allOpportunities.where((o) => o.id == opportunityId).firstOrNull;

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
          title: Text('Opportunity Details', style: TextStyle(color: context.textPrimaryColor)),
        ),
        body: Center(
          child: Text('Opportunity not found', style: TextStyle(color: context.textSecondaryColor)),
        ),
      );
    }

    Color statusColor;
    String statusText;
    switch (opp.reviewStatus) {
      case 'approved':
        statusColor = AdminColors.success;
        statusText = 'Published & Live';
        break;
      case 'pending':
        statusColor = AdminColors.warning;
        statusText = 'Pending Approval';
        break;
      case 'draft':
        statusColor = AdminColors.info;
        statusText = 'Draft / Unpublished';
        break;
      case 'archived':
        statusColor = AdminColors.textSecondary;
        statusText = 'Archived';
        break;
      case 'rejected':
        statusColor = AdminColors.error;
        statusText = 'Rejected';
        break;
      default:
        statusColor = AdminColors.textSecondary;
        statusText = opp.reviewStatus.toUpperCase();
    }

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
          'Opportunity Overview',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: context.textPrimaryColor),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AdminColors.textPrimary),
            tooltip: 'Edit Opportunity',
            onPressed: () => context.push('/admin/opportunities/edit/${opp.id}'),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: AdminColors.textPrimary),
            color: AdminColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AdminColors.border),
            ),
            onSelected: (val) {
              if (val == 'archive') {
                oppNotifier.archiveOpportunity(opp.id);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Opportunity archived')));
              } else if (val == 'delete') {
                _confirmDelete(context, opp, oppNotifier);
              }
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(
                value: 'archive',
                child: Row(
                  children: [
                    Icon(Icons.archive_outlined, size: 16, color: AdminColors.textPrimary),
                    SizedBox(width: 8),
                    Text('Archive', style: TextStyle(color: AdminColors.textPrimary)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded, size: 16, color: AdminColors.error),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: AdminColors.error)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AdminColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: statusColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: statusColor,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'ID: ${opp.id}',
                    style: const TextStyle(fontSize: 11, color: AdminColors.textSecondary),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Title & Organizer
            Text(
              opp.title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AdminColors.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.business_rounded, color: AdminColors.primary, size: 16),
                const SizedBox(width: 6),
                Text(
                  opp.organizer,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AdminColors.textPrimary),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AdminColors.surface,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    opp.organizerType,
                    style: const TextStyle(fontSize: 11, color: AdminColors.textSecondary),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Key Stats Grid
            Row(
              children: [
                Expanded(
                  child: _buildInfoCard('Category', opp.type.singularLabel, Icons.category_outlined),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildInfoCard('Mode', opp.mode, Icons.location_on_outlined),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildInfoCard('Deadline', opp.deadline, Icons.alarm_rounded),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildInfoCard('Team Size', opp.teamSize, Icons.people_outline_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildInfoCard('Prize / Reward', opp.prize ?? opp.stipend ?? 'Certificate', Icons.emoji_events_outlined),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildInfoCard('Entry Fee', opp.participationFee, Icons.payments_outlined),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // Skills
            const Text(
              'Targeted Skills',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AdminColors.textPrimary),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: opp.requiredSkills.map((s) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AdminColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AdminColors.border),
                  ),
                  child: Text(s, style: const TextStyle(fontSize: 12, color: AdminColors.textPrimary)),
                );
              }).toList(),
            ),

            const SizedBox(height: 22),

            // About
            const Text(
              'About Opportunity',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AdminColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AdminColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AdminColors.border),
              ),
              child: Text(
                opp.about,
                style: const TextStyle(fontSize: 13, color: AdminColors.textSecondary, height: 1.5),
              ),
            ),

            const SizedBox(height: 20),

            // Eligibility
            const Text(
              'Eligibility & Requirements',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AdminColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AdminColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AdminColors.border),
              ),
              child: Text(
                opp.eligibility,
                style: const TextStyle(fontSize: 13, color: AdminColors.textSecondary, height: 1.5),
              ),
            ),

            const SizedBox(height: 20),

            // Links
            const Text(
              'Verified Source & Registration Links',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AdminColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AdminColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AdminColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLinkRow('Official Source', opp.officialSource),
                  const SizedBox(height: 10),
                  _buildLinkRow('Application Portal', opp.applyUrl),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Admin Actions
            if (opp.reviewStatus == 'pending') ...[
              const Text(
                'Moderation Decision',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AdminColors.textPrimary),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        oppNotifier.approveOpportunity(opp.id);
                        ref.read(adminProvider.notifier).logAdminAction(
                          action: 'Approved Opportunity',
                          target: opp.title,
                          details: 'Opportunity published live on platform',
                          category: 'Approval',
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Opportunity Approved & Published!')),
                        );
                        context.pop();
                      },
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Approve'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminColors.success,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showRejectDialog(context, opp, oppNotifier, ref),
                      icon: const Icon(Icons.cancel_outlined, size: 18),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AdminColors.error,
                        side: const BorderSide(color: AdminColors.error),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (opp.reviewStatus == 'approved') {
                      oppNotifier.unpublishOpportunity(opp.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Opportunity unpublished (saved to drafts)')),
                      );
                    } else {
                      oppNotifier.publishOpportunity(opp.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Opportunity published live!')),
                      );
                    }
                  },
                  icon: Icon(
                    opp.reviewStatus == 'approved' ? Icons.visibility_off_outlined : Icons.publish_rounded,
                    size: 18,
                  ),
                  label: Text(opp.reviewStatus == 'approved' ? 'Unpublish Listing' : 'Publish Listing Live'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: opp.reviewStatus == 'approved' ? AdminColors.surface : AdminColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: opp.reviewStatus == 'approved' ? const BorderSide(color: AdminColors.border) : BorderSide.none,
                    ),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AdminColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AdminColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: AdminColors.textSecondary),
              const SizedBox(width: 6),
              Text(label, style: const TextStyle(fontSize: 11, color: AdminColors.textSecondary, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AdminColors.textPrimary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildLinkRow(String title, String url) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 11, color: AdminColors.textSecondary, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(
          url,
          style: const TextStyle(fontSize: 12, color: AdminColors.secondaryOrange, decoration: TextDecoration.underline),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  void _showRejectDialog(BuildContext context, Opportunity opp, OpportunityNotifier oppNotifier, WidgetRef ref) {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AdminColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AdminColors.border),
        ),
        title: const Text('Reject Opportunity', style: TextStyle(color: AdminColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Specify reason for rejection so the organizer is notified:',
              style: TextStyle(color: AdminColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: AdminColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AdminColors.border),
              ),
              child: TextField(
                controller: reasonController,
                maxLines: 3,
                style: const TextStyle(color: AdminColors.textPrimary, fontSize: 13),
                decoration: const InputDecoration(
                  hintText: 'e.g. Unverified registration link or invalid contact details',
                  hintStyle: TextStyle(color: AdminColors.textSecondary, fontSize: 12),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(10),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AdminColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              final reason = reasonController.text.trim().isEmpty ? 'Guidelines not met' : reasonController.text.trim();
              oppNotifier.rejectOpportunity(opp.id, reason);
              ref.read(adminProvider.notifier).logAdminAction(
                action: 'Rejected Opportunity',
                target: opp.title,
                details: 'Reason: $reason',
                category: 'Approval',
              );
              Navigator.pop(ctx);
              context.pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Opportunity rejected')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reject Submission'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, Opportunity opp, OpportunityNotifier oppNotifier) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AdminColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AdminColors.border),
        ),
        title: const Text('Delete Opportunity?', style: TextStyle(color: AdminColors.textPrimary)),
        content: Text(
          'Are you sure you want to delete "${opp.title}"?',
          style: const TextStyle(color: AdminColors.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AdminColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              oppNotifier.deleteOpportunity(opp.id);
              Navigator.pop(ctx);
              context.pop();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Opportunity deleted')));
            },
            style: ElevatedButton.styleFrom(backgroundColor: AdminColors.error, foregroundColor: Colors.white),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
