import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/admin_models.dart';
import '../providers/admin_provider.dart';
import '../theme/admin_colors.dart';

class FeedbackManagementScreen extends ConsumerWidget {
  const FeedbackManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adminState = ref.watch(adminProvider);
    final adminNotifier = ref.read(adminProvider.notifier);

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
          'Feedback Management',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AdminColors.textPrimary),
        ),
      ),
      body: adminState.feedbackList.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.feedback_outlined, color: AdminColors.textSecondary, size: 48),
                  SizedBox(height: 12),
                  Text('No user feedback submitted yet', style: TextStyle(color: AdminColors.textSecondary)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: adminState.feedbackList.length,
              itemBuilder: (context, index) {
                final item = adminState.feedbackList[index];
                return _buildFeedbackCard(context, item, adminNotifier);
              },
            ),
    );
  }

  Widget _buildFeedbackCard(BuildContext context, AdminFeedback item, AdminNotifier adminNotifier) {
    Color statusColor;
    switch (item.status) {
      case 'Addressed':
        statusColor = AdminColors.success;
        break;
      case 'Reviewed':
        statusColor = AdminColors.info;
        break;
      default:
        statusColor = AdminColors.warning;
    }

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
              // Rating stars
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    index < item.rating ? Icons.star_rounded : Icons.star_border_rounded,
                    color: index < item.rating ? AdminColors.warning : AdminColors.textSecondary,
                    size: 18,
                  );
                }),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item.status,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item.message,
            style: const TextStyle(fontSize: 13, color: AdminColors.textPrimary, height: 1.4),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                '${item.userEmail} (${item.userRole})',
                style: const TextStyle(fontSize: 11, color: AdminColors.secondaryOrange, fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              Text(
                item.timestamp,
                style: const TextStyle(fontSize: 10, color: AdminColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AdminColors.border, height: 1),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (item.status != 'Reviewed')
                TextButton(
                  onPressed: () {
                    adminNotifier.updateFeedbackStatus(item.id, 'Reviewed');
                  },
                  child: const Text('Mark Reviewed', style: TextStyle(fontSize: 12, color: AdminColors.info)),
                ),
              if (item.status != 'Addressed')
                TextButton(
                  onPressed: () {
                    adminNotifier.updateFeedbackStatus(item.id, 'Addressed');
                  },
                  child: const Text('Mark Addressed', style: TextStyle(fontSize: 12, color: AdminColors.success)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
