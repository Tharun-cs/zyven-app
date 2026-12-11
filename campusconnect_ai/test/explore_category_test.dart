import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:campusconnect_ai/features/opportunities/providers/opportunity_provider.dart';
import 'package:campusconnect_ai/features/opportunities/models/opportunity.dart';

void main() {
  group('Opportunity Category Filter Tests', () {
    test('Selecting category and then selecting null (All) restores all opportunities', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(opportunityProvider.notifier);

      // Initially selectedType is null ("All")
      expect(container.read(opportunityProvider).selectedType, isNull);
      final initialTotal = container.read(opportunityProvider).filteredOpportunities.length;
      expect(initialTotal, greaterThan(0));

      // Select Hackathons
      notifier.selectType(OpportunityType.hackathon);
      expect(container.read(opportunityProvider).selectedType, OpportunityType.hackathon);
      final hackathonCount = container.read(opportunityProvider).filteredOpportunities.length;
      expect(hackathonCount, lessThan(initialTotal));

      // Click "All" (which passes null)
      notifier.selectType(null);
      expect(container.read(opportunityProvider).selectedType, isNull);
      expect(container.read(opportunityProvider).filteredOpportunities.length, equals(initialTotal));
    });

    test('Tapping the currently selected category toggles it off back to All', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(opportunityProvider.notifier);

      // Select Internship
      notifier.selectType(OpportunityType.internship);
      expect(container.read(opportunityProvider).selectedType, OpportunityType.internship);

      // Tapping Internship again toggles it off
      notifier.selectType(OpportunityType.internship);
      expect(container.read(opportunityProvider).selectedType, isNull);
    });

    test('Selecting mode and then null clears mode', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(opportunityProvider.notifier);

      notifier.selectMode('Remote');
      expect(container.read(opportunityProvider).selectedMode, 'Remote');

      notifier.selectMode(null);
      expect(container.read(opportunityProvider).selectedMode, isNull);
    });
  });
}
