import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../opportunities/models/opportunity.dart';
import '../../opportunities/providers/opportunity_provider.dart';
import '../theme/admin_colors.dart';

class ExpiredOpportunitiesScreen extends ConsumerStatefulWidget {
  const ExpiredOpportunitiesScreen({super.key});

  @override
  ConsumerState<ExpiredOpportunitiesScreen> createState() => _ExpiredOpportunitiesScreenState();
}

class _ExpiredOpportunitiesScreenState extends ConsumerState<ExpiredOpportunitiesScreen> {
  final _newDeadlineController = TextEditingController();

  @override
  void dispose() {
    _newDeadlineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final oppState = ref.watch(opportunityProvider);
    final oppNotifier = ref.read(opportunityProvider.notifier);

    final expiredList = oppState.allOpportunities.where((o) => o.isExpired || o.reviewStatus == 'archived').toList();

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
          'Expired & Archived Listings',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AdminColors.textPrimary),
        ),
      ),
      body: expiredList.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.event_available_rounded, color: AdminColors.success, size: 48),
                  SizedBox(height: 12),
                  Text('No expired or archived opportunities', style: TextStyle(color: AdminColors.textSecondary)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: expiredList.length,
              itemBuilder: (context, index) {
                final opp = expiredList[index];
                return _buildExpiredCard(opp, oppNotifier);
              },
            ),
    );
  }

  Widget _buildExpiredCard(Opportunity opp, OpportunityNotifier oppNotifier) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AdminColors.surface,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  opp.type.singularLabel.toUpperCase(),
                  style: const TextStyle(fontSize: 10, color: AdminColors.textSecondary, fontWeight: FontWeight.bold),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AdminColors.textSecondary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'EXPIRED / ARCHIVED',
                  style: TextStyle(fontSize: 10, color: AdminColors.textSecondary, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            opp.title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AdminColors.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            'Organizer: ${opp.organizer} • Past Deadline: ${opp.deadline}',
            style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary),
          ),
          const SizedBox(height: 12),
          const Divider(color: AdminColors.border, height: 1),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () => _showExtendDeadlineDialog(context, opp, oppNotifier),
                icon: const Icon(Icons.alarm_add_rounded, size: 16, color: AdminColors.primary),
                label: const Text('Extend Deadline', style: TextStyle(color: AdminColors.primary, fontSize: 12)),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () {
                  oppNotifier.deleteOpportunity(opp.id);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Removed permanently')));
                },
                icon: const Icon(Icons.delete_outline_rounded, size: 16, color: AdminColors.error),
                label: const Text('Delete', style: TextStyle(color: AdminColors.error, fontSize: 12)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showExtendDeadlineDialog(BuildContext context, Opportunity opp, OpportunityNotifier oppNotifier) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AdminColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AdminColors.border)),
        title: const Text('Extend Deadline', style: TextStyle(color: AdminColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter new registration deadline to republish listing live:',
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
                controller: _newDeadlineController,
                style: const TextStyle(color: AdminColors.textPrimary, fontSize: 13),
                decoration: const InputDecoration(
                  hintText: 'e.g. Dec 15, 2026',
                  hintStyle: TextStyle(color: AdminColors.textSecondary, fontSize: 12),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(12),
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
              final newDeadline = _newDeadlineController.text.trim().isEmpty ? 'Extended' : _newDeadlineController.text.trim();
              final updated = opp.copyWith(
                deadline: newDeadline,
                deadlineDate: DateTime.now().add(const Duration(days: 20)),
                reviewStatus: 'approved',
              );
              oppNotifier.updateOpportunity(updated);
              _newDeadlineController.clear();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Listing renewed and published live!')));
            },
            style: ElevatedButton.styleFrom(backgroundColor: AdminColors.primary, foregroundColor: Colors.white),
            child: const Text('Renew & Publish'),
          ),
        ],
      ),
    );
  }
}
