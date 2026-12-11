import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/admin_models.dart';
import '../providers/admin_provider.dart';
import '../theme/admin_colors.dart';

class OrganizerManagementScreen extends ConsumerStatefulWidget {
  const OrganizerManagementScreen({super.key});

  @override
  ConsumerState<OrganizerManagementScreen> createState() => _OrganizerManagementScreenState();
}

class _OrganizerManagementScreenState extends ConsumerState<OrganizerManagementScreen> {
  String _selectedStatus = 'all'; // all, verified, pending, rejected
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

    final filtered = adminState.organizers.where((o) {
      if (_selectedStatus == 'verified' && o.status != OrganizerVerificationStatus.verified) return false;
      if (_selectedStatus == 'pending' && o.status != OrganizerVerificationStatus.pending) return false;
      if (_selectedStatus == 'rejected' && o.status != OrganizerVerificationStatus.rejected) return false;

      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return o.name.toLowerCase().contains(q) ||
            o.type.toLowerCase().contains(q) ||
            o.contactEmail.toLowerCase().contains(q);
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
          'Organizer Management',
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
                  hintText: 'Search organizer name, email, type...',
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

          // Horizontal Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                _buildFilterChip('all', 'All (${adminState.organizers.length})'),
                _buildFilterChip('pending', 'Pending (${adminState.organizers.where((o) => o.status == OrganizerVerificationStatus.pending).length})'),
                _buildFilterChip('verified', 'Verified (${adminState.organizers.where((o) => o.status == OrganizerVerificationStatus.verified).length})'),
                _buildFilterChip('rejected', 'Rejected (${adminState.organizers.where((o) => o.status == OrganizerVerificationStatus.rejected).length})'),
              ],
            ),
          ),

          const SizedBox(height: 6),

          // Organizers List
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.domain_disabled_rounded, color: AdminColors.textSecondary, size: 48),
                        SizedBox(height: 12),
                        Text('No organizers found', style: TextStyle(color: AdminColors.textSecondary)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final org = filtered[index];
                      return _buildOrganizerCard(org);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String key, String label) {
    final isSelected = _selectedStatus == key;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () => setState(() => _selectedStatus = key),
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

  Widget _buildOrganizerCard(AdminOrganizer org) {
    Color statusColor;
    String statusLabel;
    switch (org.status) {
      case OrganizerVerificationStatus.verified:
        statusColor = AdminColors.success;
        statusLabel = 'Verified Partner';
        break;
      case OrganizerVerificationStatus.pending:
        statusColor = AdminColors.warning;
        statusLabel = 'Verification Pending';
        break;
      case OrganizerVerificationStatus.rejected:
        statusColor = AdminColors.error;
        statusLabel = 'Rejected';
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AdminColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.push('/admin/organizers/verify/${org.id}'),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AdminColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.apartment_rounded, color: AdminColors.primary, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  org.name,
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AdminColors.textPrimary),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (org.status == OrganizerVerificationStatus.verified) ...[
                                const SizedBox(width: 4),
                                const Icon(Icons.verified, size: 14, color: AdminColors.success),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(org.type, style: const TextStyle(fontSize: 12, color: AdminColors.textSecondary)),
                          const SizedBox(height: 2),
                          Text(org.contactEmail, style: const TextStyle(fontSize: 11, color: AdminColors.textSecondary)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${org.createdOpportunitiesCount} Published Opportunities',
                      style: const TextStyle(fontSize: 11, color: AdminColors.textSecondary),
                    ),
                    Row(
                      children: const [
                        Text('Review Details', style: TextStyle(fontSize: 12, color: AdminColors.secondaryOrange, fontWeight: FontWeight.w700)),
                        SizedBox(width: 2),
                        Icon(Icons.arrow_forward_ios_rounded, size: 10, color: AdminColors.secondaryOrange),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
