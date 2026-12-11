import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/admin_models.dart';
import '../providers/admin_provider.dart';
import '../theme/admin_colors.dart';

class AdminNotificationsScreen extends ConsumerWidget {
  const AdminNotificationsScreen({super.key});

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
          'Admin Notifications',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AdminColors.textPrimary),
        ),
        actions: [
          if (adminState.unreadNotificationsCount > 0)
            TextButton(
              onPressed: () => adminNotifier.markAllNotificationsRead(),
              child: const Text('Mark all read', style: TextStyle(color: AdminColors.secondaryOrange, fontSize: 13, fontWeight: FontWeight.bold)),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: adminState.notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.notifications_off_outlined, color: AdminColors.textSecondary, size: 48),
                  SizedBox(height: 12),
                  Text('No notifications', style: TextStyle(color: AdminColors.textSecondary)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: adminState.notifications.length,
              itemBuilder: (context, index) {
                final item = adminState.notifications[index];
                return _buildNotificationCard(context, item, adminNotifier);
              },
            ),
    );
  }

  Widget _buildNotificationCard(BuildContext context, AdminNotificationItem item, AdminNotifier adminNotifier) {
    IconData icon;
    Color iconColor;
    String targetRoute;

    switch (item.type) {
      case 'approval':
        icon = Icons.fact_check_rounded;
        iconColor = AdminColors.warning;
        targetRoute = '/admin/approvals';
        break;
      case 'report':
        icon = Icons.shield_outlined;
        iconColor = AdminColors.error;
        targetRoute = '/admin/reports';
        break;
      case 'organizer':
        icon = Icons.verified_user_outlined;
        iconColor = AdminColors.success;
        targetRoute = '/admin/organizers';
        break;
      default:
        icon = Icons.info_outline_rounded;
        iconColor = AdminColors.info;
        targetRoute = '/admin/dashboard';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: item.isRead ? AdminColors.card : AdminColors.card.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: item.isRead ? AdminColors.border : AdminColors.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (!item.isRead) {
              adminNotifier.markNotificationRead(item.id);
            }
            context.push(targetRoute);
          },
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: item.isRead ? FontWeight.w600 : FontWeight.w800,
                                color: AdminColors.textPrimary,
                              ),
                            ),
                          ),
                          if (!item.isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AdminColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.message,
                        style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary, height: 1.3),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.timestamp,
                        style: const TextStyle(fontSize: 10, color: AdminColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
