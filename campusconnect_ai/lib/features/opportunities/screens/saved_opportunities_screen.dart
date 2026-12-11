import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/cc_opportunity_card.dart';
import '../providers/opportunity_provider.dart';

class SavedOpportunitiesScreen extends ConsumerWidget {
  const SavedOpportunitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final oppState = ref.watch(opportunityProvider);
    final savedList = oppState.allOpportunities.where((o) => o.isSaved).toList();

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.bg,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: context.textPrimaryColor),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Saved Opportunities',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: context.textPrimaryColor,
          ),
        ),
      ),
      body: SafeArea(
        child: savedList.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.bookmark_outline_rounded,
                        size: 56,
                        color: context.textMutedColor.withOpacity(0.5),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'No saved opportunities yet',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimaryColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tap the bookmark icon on any opportunity details page to save it for later.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: context.textSecondaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: savedList.length,
                itemBuilder: (context, i) {
                  final opp = savedList[i];
                  return CCOpportunityCard(
                    opportunity: opp,
                    onTap: () => context.push('/opportunity/${opp.id}'),
                  );
                },
              ),
      ),
    );
  }
}
