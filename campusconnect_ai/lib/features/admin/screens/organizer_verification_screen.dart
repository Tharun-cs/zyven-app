import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/admin_models.dart';
import '../providers/admin_provider.dart';
import '../theme/admin_colors.dart';

class OrganizerVerificationScreen extends ConsumerStatefulWidget {
  final String organizerId;

  const OrganizerVerificationScreen({super.key, required this.organizerId});

  @override
  ConsumerState<OrganizerVerificationScreen> createState() => _OrganizerVerificationScreenState();
}

class _OrganizerVerificationScreenState extends ConsumerState<OrganizerVerificationScreen> {
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(adminProvider);
    final adminNotifier = ref.read(adminProvider.notifier);
    final org = adminState.organizers.where((o) => o.id == widget.organizerId).firstOrNull;

    if (org == null) {
      return Scaffold(
        backgroundColor: AdminColors.background,
        appBar: AppBar(
          backgroundColor: AdminColors.background,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AdminColors.textPrimary),
            onPressed: () => context.pop(),
          ),
          title: const Text('Organizer Verification', style: TextStyle(color: AdminColors.textPrimary)),
        ),
        body: const Center(
          child: Text('Organizer profile not found', style: TextStyle(color: AdminColors.textSecondary)),
        ),
      );
    }

    Color statusColor;
    String statusLabel;
    switch (org.status) {
      case OrganizerVerificationStatus.verified:
        statusColor = AdminColors.success;
        statusLabel = 'Verified Organization';
        break;
      case OrganizerVerificationStatus.pending:
        statusColor = AdminColors.warning;
        statusLabel = 'Verification Requested';
        break;
      case OrganizerVerificationStatus.rejected:
        statusColor = AdminColors.error;
        statusLabel = 'Verification Rejected';
        break;
    }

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
          'Verification Review',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AdminColors.textPrimary),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: statusColor.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    org.status == OrganizerVerificationStatus.verified
                        ? Icons.verified_user_rounded
                        : org.status == OrganizerVerificationStatus.pending
                            ? Icons.pending_actions_rounded
                            : Icons.gpp_bad_rounded,
                    color: statusColor,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          statusLabel,
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: statusColor),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Requested on: ${org.requestedDate}',
                          style: const TextStyle(fontSize: 11, color: AdminColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Profile info
            Text(
              org.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AdminColors.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(org.type, style: const TextStyle(fontSize: 13, color: AdminColors.textSecondary)),

            const SizedBox(height: 18),

            // Details Table
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AdminColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AdminColors.border),
              ),
              child: Column(
                children: [
                  _buildMetaRow('Official Email', org.contactEmail),
                  const Divider(color: AdminColors.border, height: 16),
                  _buildMetaRow('Official Portal / Website', org.website),
                  const Divider(color: AdminColors.border, height: 16),
                  _buildMetaRow('Submitted Proof', org.submittedDocuments),
                  const Divider(color: AdminColors.border, height: 16),
                  _buildMetaRow('Opportunities Posted', '${org.createdOpportunitiesCount} listings'),
                  if (org.verifiedDate != null) ...[
                    const Divider(color: AdminColors.border, height: 16),
                    _buildMetaRow('Verified On', org.verifiedDate!),
                  ],
                  if (org.rejectionReason != null) ...[
                    const Divider(color: AdminColors.border, height: 16),
                    _buildMetaRow('Rejection Reason', org.rejectionReason!),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Action Buttons
            const Text(
              'Verification Decision',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AdminColors.textPrimary),
            ),
            const SizedBox(height: 12),

            if (org.status != OrganizerVerificationStatus.verified) ...[
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    adminNotifier.verifyOrganizer(org.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Organizer verified and approved as official partner!')),
                    );
                    context.pop();
                  },
                  icon: const Icon(Icons.verified, size: 20),
                  label: const Text('Approve & Verify Organizer', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.success,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],

            if (org.status != OrganizerVerificationStatus.rejected) ...[
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () => _showRejectDialog(context, org, adminNotifier),
                  icon: const Icon(Icons.close_rounded, size: 20),
                  label: Text(
                    org.status == OrganizerVerificationStatus.verified ? 'Revoke Verification' : 'Reject Verification',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AdminColors.error,
                    side: const BorderSide(color: AdminColors.error),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

  Widget _buildMetaRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary, fontWeight: FontWeight.w600)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AdminColors.textPrimary),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }

  void _showRejectDialog(BuildContext context, AdminOrganizer org, AdminNotifier adminNotifier) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AdminColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AdminColors.border)),
        title: const Text('Reject Verification', style: TextStyle(color: AdminColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Specify reason for rejecting verification:',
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
                  hintText: 'e.g. Incomplete institutional documentation or expired affiliation',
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
              final reason = _reasonController.text.trim().isEmpty ? 'Documentation incomplete' : _reasonController.text.trim();
              adminNotifier.rejectOrganizer(org.id, reason);
              Navigator.pop(ctx);
              context.pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Organizer verification rejected')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AdminColors.error, foregroundColor: Colors.white),
            child: const Text('Confirm Rejection'),
          ),
        ],
      ),
    );
  }
}
