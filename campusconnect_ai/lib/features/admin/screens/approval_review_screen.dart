import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../opportunities/models/opportunity.dart';
import '../../opportunities/providers/opportunity_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../providers/admin_provider.dart';
import '../theme/admin_colors.dart';

class ApprovalReviewScreen extends ConsumerStatefulWidget {
  final String opportunityId;

  const ApprovalReviewScreen({super.key, required this.opportunityId});

  @override
  ConsumerState<ApprovalReviewScreen> createState() => _ApprovalReviewScreenState();
}

class _ApprovalReviewScreenState extends ConsumerState<ApprovalReviewScreen> {
  final _reasonController = TextEditingController();
  final _correctionController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    _correctionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final oppState = ref.watch(opportunityProvider);
    final oppNotifier = ref.read(opportunityProvider.notifier);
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
          title: Text('Review Submission', style: TextStyle(color: context.textPrimaryColor)),
        ),
        body: Center(
          child: Text('Submission not found or already reviewed', style: TextStyle(color: context.textSecondaryColor)),
        ),
      );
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
          'Approval Review',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: context.textPrimaryColor),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AdminColors.textPrimary),
            tooltip: 'Edit before approving',
            onPressed: () => context.push('/admin/opportunities/edit/${opp.id}'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AdminColors.warning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AdminColors.warning.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.pending_actions_rounded, color: AdminColors.warning, size: 24),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Awaiting Administrative Approval',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AdminColors.textPrimary),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Carefully verify legitimacy, registration links, and eligibility before publishing.',
                          style: TextStyle(fontSize: 11, color: AdminColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Opportunity Details Section
            Text(
              opp.title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AdminColors.textPrimary),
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
                  decoration: BoxDecoration(color: AdminColors.surface, borderRadius: BorderRadius.circular(6)),
                  child: Text(opp.organizerType, style: const TextStyle(fontSize: 11, color: AdminColors.textSecondary)),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Metadata card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AdminColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AdminColors.border),
              ),
              child: Column(
                children: [
                  _buildMetaRow('Category', opp.type.singularLabel),
                  const Divider(color: AdminColors.border, height: 16),
                  _buildMetaRow('Event Mode', opp.mode),
                  const Divider(color: AdminColors.border, height: 16),
                  _buildMetaRow('Deadline', opp.deadline),
                  const Divider(color: AdminColors.border, height: 16),
                  _buildMetaRow('Team Size', opp.teamSize),
                  const Divider(color: AdminColors.border, height: 16),
                  _buildMetaRow('Prize Pool', opp.prize ?? 'N/A'),
                  const Divider(color: AdminColors.border, height: 16),
                  _buildMetaRow('Participation Fee', opp.participationFee),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Skills
            const Text(
              'Targeted Skills',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AdminColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: opp.requiredSkills.map((s) {
                return Chip(
                  backgroundColor: AdminColors.surface,
                  side: const BorderSide(color: AdminColors.border),
                  label: Text(s, style: const TextStyle(color: AdminColors.textPrimary, fontSize: 12)),
                );
              }).toList(),
            ),

            const SizedBox(height: 18),

            // About text
            const Text(
              'About Opportunity',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AdminColors.textPrimary),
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
              child: Text(opp.about, style: const TextStyle(fontSize: 13, color: AdminColors.textSecondary, height: 1.5)),
            ),

            const SizedBox(height: 18),

            // Links Verification
            const Text(
              'Application Portal Link',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AdminColors.textPrimary),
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
              child: Row(
                children: [
                  const Icon(Icons.link_rounded, color: AdminColors.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      opp.applyUrl,
                      style: const TextStyle(fontSize: 12, color: AdminColors.secondaryOrange),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Action Buttons Bar
            const Text(
              'Decision Actions',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AdminColors.textPrimary),
            ),
            const SizedBox(height: 12),

            // 1. Approve
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  oppNotifier.approveOpportunity(opp.id);
                  ref.read(adminProvider.notifier).logAdminAction(
                    action: 'Approved Submission',
                    target: opp.title,
                    details: 'Published immediately to mobile student feed',
                    category: 'Approval',
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Opportunity successfully approved and published!')),
                  );
                  context.pop();
                },
                icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
                label: const Text('Approve & Publish Live', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminColors.success,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // 2. Request Correction
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () => _showCorrectionDialog(context, opp, oppNotifier),
                icon: const Icon(Icons.edit_note_rounded, size: 20),
                label: const Text('Request Corrections', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AdminColors.warning,
                  side: const BorderSide(color: AdminColors.warning),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // 3. Reject
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () => _showRejectDialog(context, opp, oppNotifier),
                icon: const Icon(Icons.cancel_outlined, size: 20),
                label: const Text('Reject Submission', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AdminColors.error,
                  side: const BorderSide(color: AdminColors.error),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildMetaRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary, fontWeight: FontWeight.w600)),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AdminColors.textPrimary)),
      ],
    );
  }

  void _showCorrectionDialog(BuildContext context, Opportunity opp, OpportunityNotifier oppNotifier) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AdminColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AdminColors.border)),
        title: const Text('Request Corrections', style: TextStyle(color: AdminColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Specify changes or additional details required from the organizer:',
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
                controller: _correctionController,
                maxLines: 3,
                style: const TextStyle(color: AdminColors.textPrimary, fontSize: 13),
                decoration: const InputDecoration(
                  hintText: 'e.g. Please clarify eligibility criteria and provide working registration URL.',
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
              final note = _correctionController.text.trim().isEmpty ? 'Review requirements' : _correctionController.text.trim();
              oppNotifier.requestCorrectionOpportunity(opp.id, note);
              ref.read(adminProvider.notifier).logAdminAction(
                action: 'Requested Corrections',
                target: opp.title,
                details: 'Note: $note',
                category: 'Approval',
              );
              Navigator.pop(ctx);
              context.pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Correction request sent to submitter')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AdminColors.warning, foregroundColor: Colors.black),
            child: const Text('Send Request', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(BuildContext context, Opportunity opp, OpportunityNotifier oppNotifier) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AdminColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AdminColors.border)),
        title: const Text('Reject Opportunity', style: TextStyle(color: AdminColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Specify reason for rejection:',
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
                controller: _reasonController,
                maxLines: 3,
                style: const TextStyle(color: AdminColors.textPrimary, fontSize: 13),
                decoration: const InputDecoration(
                  hintText: 'e.g. Unverified sponsor, scam alert, duplicate listing...',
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
              final reason = _reasonController.text.trim().isEmpty ? 'Submission does not meet guidelines' : _reasonController.text.trim();
              oppNotifier.rejectOpportunity(opp.id, reason);
              ref.read(adminProvider.notifier).logAdminAction(
                action: 'Rejected Submission',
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
            style: ElevatedButton.styleFrom(backgroundColor: AdminColors.error, foregroundColor: Colors.white),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }
}
