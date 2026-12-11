import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../opportunities/models/opportunity.dart';
import '../../opportunities/providers/opportunity_provider.dart';

class AdminReviewScreen extends ConsumerStatefulWidget {
  const AdminReviewScreen({super.key});

  @override
  ConsumerState<AdminReviewScreen> createState() => _AdminReviewScreenState();
}

class _AdminReviewScreenState extends ConsumerState<AdminReviewScreen> {
  String _activeTab = 'Pending'; // 'Pending', 'Approved', 'Rejected'

  void _showRejectDialog(Opportunity opp) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Reject: ${opp.title}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Please provide a specific rejection reason for the organizer:',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'e.g. Official source link invalid or requires verified organizer domain.',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final reason = reasonController.text.trim().isEmpty
                  ? 'Incomplete information or unverified official portal.'
                  : reasonController.text.trim();

              ref.read(opportunityProvider.notifier).rejectOpportunity(opp.id, reason);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Rejected "${opp.title}". Reason logged.'),
                  backgroundColor: AppColors.error,
                ),
              );
            },
            child: const Text('Confirm Reject'),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String label, int count, bool isSelected, VoidCallback onTap) {
    final display = count > 0 ? '$label ($count)' : label;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : (context.isDark ? AppColors.darkCard : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : context.borderColor,
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [],
        ),
        child: Text(
          display,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? Colors.white : (context.isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
          ),
        ),
      ),
    );
  }

  Widget _buildAdminCard(Opportunity opp) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.borderColor, width: 1),
        boxShadow: context.isDark ? null : [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.lavender,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(
                      opp.type == OpportunityType.hackathon
                          ? Icons.code_rounded
                          : (opp.type == OpportunityType.internship
                              ? Icons.business_center_rounded
                              : Icons.event_available_rounded),
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        opp.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        opp.organizer,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${opp.type.label}  •  ${opp.dateRange}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (opp.reviewStatus == 'rejected' && opp.rejectionReason != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.errorLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: AppColors.error, size: 16),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Reason: ${opp.rejectionReason}',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.errorText),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 14),

            // Action Buttons: Approve & Reject (Matching reference artboard 11)
            if (opp.reviewStatus == 'pending')
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.check_circle_outline_rounded, size: 16, color: AppColors.success),
                      label: const Text(
                        'Approve',
                        style: TextStyle(
                          color: AppColors.successText,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.successLight,
                        side: const BorderSide(color: Color(0xFFB4F3DB)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onPressed: () {
                        ref.read(opportunityProvider.notifier).approveOpportunity(opp.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Approved "${opp.title}"! Visible in public Explore feed.'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.delete_outline_rounded, size: 16, color: AppColors.error),
                      label: const Text(
                        'Reject',
                        style: TextStyle(
                          color: AppColors.errorText,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.errorLight,
                        side: const BorderSide(color: Color(0xFFFFCCD4)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onPressed: () => _showRejectDialog(opp),
                    ),
                  ),
                ],
              )
            else
              Container(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: opp.reviewStatus == 'approved' ? AppColors.successLight : AppColors.errorLight,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    opp.reviewStatus == 'approved' ? 'Approved & Public ✓' : 'Rejected',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: opp.reviewStatus == 'approved' ? AppColors.successText : AppColors.errorText,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final oppState = ref.watch(opportunityProvider);

    final pendingList =
        oppState.allOpportunities.where((o) => o.reviewStatus == 'pending').toList();
    final approvedList =
        oppState.allOpportunities.where((o) => o.reviewStatus == 'approved').toList();
    final rejectedList =
        oppState.allOpportunities.where((o) => o.reviewStatus == 'rejected').toList();

    List<Opportunity> currentList;
    if (_activeTab == 'Pending') {
      currentList = pendingList;
    } else if (_activeTab == 'Approved') {
      currentList = approvedList;
    } else {
      currentList = rejectedList;
    }

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.bg,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: context.textPrimaryColor),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Review Queue',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: context.textPrimaryColor,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tabs: Pending (8), Approved, Rejected (Matching Reference Artboard 11)
              Row(
                children: [
                  _buildTab(
                    'Pending',
                    pendingList.length,
                    _activeTab == 'Pending',
                    () => setState(() => _activeTab = 'Pending'),
                  ),
                  const SizedBox(width: 8),
                  _buildTab(
                    'Approved',
                    approvedList.length,
                    _activeTab == 'Approved',
                    () => setState(() => _activeTab = 'Approved'),
                  ),
                  const SizedBox(width: 8),
                  _buildTab(
                    'Rejected',
                    rejectedList.length,
                    _activeTab == 'Rejected',
                    () => setState(() => _activeTab = 'Rejected'),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              if (currentList.isEmpty)
                Container(
                  padding: const EdgeInsets.all(40),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      Icon(Icons.done_all_rounded, size: 48, color: AppColors.textMuted.withOpacity(0.5)),
                      const SizedBox(height: 12),
                      Text(
                        'No $_activeTab submissions',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...currentList.map((opp) => _buildAdminCard(opp)),
            ],
          ),
        ),
      ),
    );
  }
}
