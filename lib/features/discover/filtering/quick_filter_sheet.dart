import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/neubrutalist.dart';
import 'discover_filter_state.dart';
import 'discover_filters.dart';
import 'filter_engine.dart';
import 'discover_profile_repository.dart';

enum QuickFilterAction { applied, advanced }

Future<QuickFilterAction?> showDiscoverQuickFilters({
  required BuildContext context,
  required WidgetRef ref,
}) {
  ref.read(discoverFilterControllerProvider.notifier).beginDraft();
  return showModalBottomSheet<QuickFilterAction>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.paper,
    shape: const RoundedRectangleBorder(
      side: BorderSide(color: AppColors.black, width: 4),
      borderRadius: BorderRadius.zero,
    ),
    builder: (_) => const QuickFilterSheet(),
  );
}

class QuickFilterSheet extends ConsumerWidget {
  const QuickFilterSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(discoverFilterControllerProvider);
    final filters = state.draft;
    final controller = ref.read(discoverFilterControllerProvider.notifier);
    final profiles = ref.watch(discoverProfileRepositoryProvider).profiles;
    final locationNames = {
      for (final location in availableFilterLocations(profiles))
        location.id: location.label,
    };
    final chips = <({String label, VoidCallback remove})>[];

    if (filters.locationPriority != FilterPriority.doesntMatter) {
      for (final id in filters.locations) {
        chips.add((
          label: locationNames[id] ?? id.split(':').last,
          remove: () => controller.updateDraft(
            filters.withLocation(id, selected: false),
          ),
        ));
      }
    }
    if (filters.budgetEnabled &&
        filters.budgetPriority != FilterPriority.doesntMatter) {
      chips.add((
        label: '₹${filters.minimumBudget}–${filters.maximumBudget}',
        remove: () => controller.updateDraft(
          filters.copyWith(budgetEnabled: false),
        ),
      ));
    }
    for (final entry in filters.selections.entries) {
      if (entry.value.priority == FilterPriority.doesntMatter) continue;
      for (final value in entry.value.values) {
        chips.add((
          label: '${entry.key.label}: $value',
          remove: () => controller.updateDraft(
            filters.withOption(entry.key, value, selected: false),
          ),
        ));
      }
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'FILTER YOUR PEOPLE',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                  ),
                ),
                Text(
                  '${filters.activeFilterCount} ACTIVE',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                IconButton(
                  tooltip: 'Close filters',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (chips.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No filters applied. Choose what matters to you.'),
              )
            else
              Flexible(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final chip in chips.take(6))
                        _RemovableFilterChip(
                          label: chip.label,
                          onRemove: chip.remove,
                        ),
                      if (chips.length > 6)
                        _RemovableFilterChip(
                          label: '+${chips.length - 6} MORE',
                          onRemove: () {},
                          canRemove: false,
                        ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => controller.updateDraft(DiscoverFilters()),
              child: const Text(
                'RESET ALL',
                style: TextStyle(
                  color: AppColors.black,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(
                context,
                QuickFilterAction.advanced,
              ),
              child: const Text(
                'ADVANCED FILTERS →',
                style: TextStyle(
                  color: AppColors.black,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: NBButton(
                label: 'SHOW PEOPLE',
                onPressed: () {
                  controller.applyDraft();
                  Navigator.pop(context, QuickFilterAction.applied);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RemovableFilterChip extends StatelessWidget {
  const _RemovableFilterChip({
    required this.label,
    required this.onRemove,
    this.canRemove = true,
  });

  final String label;
  final VoidCallback onRemove;
  final bool canRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.only(left: 10, right: 2),
      decoration: BoxDecoration(
        color: AppColors.yellow,
        border: Border.all(color: AppColors.black, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label.toUpperCase(),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
            ),
          ),
          if (canRemove)
            IconButton(
              tooltip: 'Remove $label filter',
              onPressed: onRemove,
              icon: const Icon(Icons.close, size: 18),
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              padding: EdgeInsets.zero,
            ),
        ],
      ),
    );
  }
}
