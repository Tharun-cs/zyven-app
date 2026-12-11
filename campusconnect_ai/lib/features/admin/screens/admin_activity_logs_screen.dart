import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/admin_models.dart';
import '../providers/admin_provider.dart';
import '../theme/admin_colors.dart';

class AdminActivityLogsScreen extends ConsumerStatefulWidget {
  const AdminActivityLogsScreen({super.key});

  @override
  ConsumerState<AdminActivityLogsScreen> createState() => _AdminActivityLogsScreenState();
}

class _AdminActivityLogsScreenState extends ConsumerState<AdminActivityLogsScreen> {
  String _selectedCategory = 'all'; // all, Approval, Moderation, Opportunity, Settings
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(adminProvider);

    final filtered = adminState.activityLogs.where((log) {
      if (_selectedCategory != 'all' && log.category.toLowerCase() != _selectedCategory.toLowerCase()) return false;
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return log.action.toLowerCase().contains(q) ||
            log.target.toLowerCase().contains(q) ||
            log.details.toLowerCase().contains(q) ||
            log.adminEmail.toLowerCase().contains(q);
      }
      return true;
    }).toList();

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
          'Admin Audit Logs',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AdminColors.textPrimary),
        ),
      ),
      body: Column(
        children: [
          // Search Field
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              decoration: BoxDecoration(
                color: AdminColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AdminColors.border),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                style: const TextStyle(color: AdminColors.textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Search audit logs...',
                  hintStyle: const TextStyle(color: AdminColors.textSecondary, fontSize: 13),
                  prefixIcon: const Icon(Icons.search_rounded, color: AdminColors.textSecondary, size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: AdminColors.textSecondary, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ),
          ),

          // Category Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                _buildCategoryChip('all', 'All Logs (${adminState.activityLogs.length})'),
                _buildCategoryChip('Approval', 'Approvals'),
                _buildCategoryChip('Opportunity', 'Opportunities'),
                _buildCategoryChip('Moderation', 'Moderation'),
                _buildCategoryChip('Settings', 'Settings'),
              ],
            ),
          ),

          const SizedBox(height: 6),

          // Logs List
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.history_edu_outlined, color: AdminColors.textSecondary, size: 48),
                        SizedBox(height: 12),
                        Text('No audit logs match criteria', style: TextStyle(color: AdminColors.textSecondary)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final log = filtered[index];
                      return _buildLogCard(log);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String key, String label) {
    final isSelected = _selectedCategory.toLowerCase() == key.toLowerCase();
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () => setState(() => _selectedCategory = key),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AdminColors.primary : AdminColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isSelected ? AdminColors.primary : AdminColors.border),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? Colors.white : AdminColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogCard(AdminActivityLog log) {
    Color catColor;
    IconData catIcon;
    switch (log.category) {
      case 'Approval':
        catColor = AdminColors.warning;
        catIcon = Icons.fact_check_rounded;
        break;
      case 'Opportunity':
        catColor = AdminColors.primary;
        catIcon = Icons.local_activity_rounded;
        break;
      case 'Moderation':
        catColor = AdminColors.error;
        catIcon = Icons.security_rounded;
        break;
      default:
        catColor = AdminColors.info;
        catIcon = Icons.tune_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AdminColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AdminColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: catColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(catIcon, color: catColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      log.action,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AdminColors.textPrimary),
                    ),
                    Text(
                      log.timestamp,
                      style: const TextStyle(fontSize: 10, color: AdminColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'Target: ${log.target}',
                  style: const TextStyle(fontSize: 12, color: AdminColors.secondaryOrange, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  log.details,
                  style: const TextStyle(fontSize: 11, color: AdminColors.textSecondary),
                ),
                const SizedBox(height: 4),
                Text(
                  'Operator: ${log.adminEmail}',
                  style: const TextStyle(fontSize: 10, color: AdminColors.textSecondary, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
