import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/neubrutalist.dart';
import 'discover_filter_state.dart';
import 'discover_filters.dart';
import 'filter_engine.dart';
import 'discover_profile_repository.dart';

class FilterScreen extends ConsumerStatefulWidget {
  const FilterScreen({super.key});

  @override
  ConsumerState<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends ConsumerState<FilterScreen> {
  final _locationSearch = TextEditingController();
  bool _isLeaving = false;

  @override
  void initState() {
    super.initState();
    ref.read(discoverFilterControllerProvider.notifier).beginDraft();
  }

  @override
  void dispose() {
    _locationSearch.dispose();
    super.dispose();
  }

  void _saveAndPop() {
    if (_isLeaving) return;
    _isLeaving = true;
    ref.read(discoverFilterControllerProvider.notifier).applyDraft();
    if (mounted) context.pop();
  }

  void _resetAll(DiscoverFilterController controller) {
    _locationSearch.clear();
    controller.updateDraft(DiscoverFilters());
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final filterState = ref.watch(discoverFilterControllerProvider);
    final filters = filterState.draft;
    final controller = ref.read(discoverFilterControllerProvider.notifier);
    final profileData = ref.watch(discoverProfileRepositoryProvider).profiles;
    final locations = availableFilterLocations(profileData);
    final query = _locationSearch.text.trim().toLowerCase();
    final visibleLocations = locations
        .where(
          (location) =>
              query.isEmpty || location.searchText.contains(query),
        )
        .toList(growable: false);

    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _saveAndPop();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Back to people',
                      onPressed: _saveAndPop,
                      icon: const Icon(Icons.arrow_back),
                      style: IconButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        foregroundColor: AppColors.black,
                        backgroundColor: AppColors.white,
                        shape: const RoundedRectangleBorder(
                          side: BorderSide(color: AppColors.black, width: 3),
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _resetAll(controller),
                      child: const Text(
                        'RESET ALL',
                        style: TextStyle(
                          color: AppColors.black,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FIND YOUR KIND OF FLATMATE.',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Set your preferences. We'll help you find people who fit your lifestyle.",
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${filters.activeFilterCount} ACTIVE FILTERS',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  children: [
                    _LocationAndBudgetSection(
                      filters: filters,
                      locations: visibleLocations,
                      searchController: _locationSearch,
                      onSearchChanged: (_) => setState(() {}),
                      onChanged: controller.updateDraft,
                    ),
                    const SizedBox(height: 12),
                    for (final category in FilterCategory.values) ...[
                      _FilterCategorySection(
                        category: category,
                        filters: filters,
                        onChanged: controller.updateDraft,
                      ),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 12),
                    const Text(
                      'Demo filters use sample profile details only. Real user profiles and server-side filtering are not connected yet.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: NBButton(
                    label: 'APPLY FILTERS · ${filters.activeFilterCount}',
                    onPressed: _saveAndPop,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocationAndBudgetSection extends StatelessWidget {
  const _LocationAndBudgetSection({
    required this.filters,
    required this.locations,
    required this.searchController,
    required this.onSearchChanged,
    required this.onChanged,
  });

  final DiscoverFilters filters;
  final List<FilterLocation> locations;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<DiscoverFilters> onChanged;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'LOCATION & BUDGET',
      description:
          'Choose city or locality. Budget refers to a flatmate’s monthly affordability, not property rent.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            decoration: const InputDecoration(
              labelText: 'Search country, state, city, or locality',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.zero,
                borderSide: BorderSide(color: AppColors.black, width: 2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.zero,
                borderSide: BorderSide(color: AppColors.black, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final location in locations)
                _FilterOptionButton(
                  label: '${location.label} · ${location.kind.toUpperCase()}',
                  selected: filters.locations.contains(location.id),
                  onPressed: () => onChanged(
                    filters.withLocation(
                      location.id,
                      selected: !filters.locations.contains(location.id),
                    ),
                  ),
                ),
            ],
          ),
          if (filters.locations.isNotEmpty) ...[
            const SizedBox(height: 12),
            _PrioritySelector(
              value: filters.locationPriority,
              onChanged: (priority) =>
                  onChanged(filters.copyWith(locationPriority: priority)),
            ),
          ],
          const Divider(height: 28),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'MONTHLY BUDGET',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              Checkbox(
                value: filters.budgetEnabled,
                activeColor: AppColors.yellow,
                checkColor: AppColors.black,
                side: const BorderSide(color: AppColors.black, width: 2),
                onChanged: (enabled) => onChanged(
                  filters.copyWith(budgetEnabled: enabled ?? false),
                ),
              ),
              const Text('USE'),
            ],
          ),
          if (filters.budgetEnabled) ...[
            Text(
              '₹${filters.minimumBudget} – ₹${filters.maximumBudget} / month',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            RangeSlider(
              values: RangeValues(
                filters.minimumBudget.toDouble(),
                filters.maximumBudget.toDouble(),
              ),
              min: 5000,
              max: 50000,
              divisions: 45,
              activeColor: AppColors.black,
              onChanged: (range) => onChanged(
                filters.copyWith(
                  minimumBudget: range.start.round(),
                  maximumBudget: range.end.round(),
                ),
              ),
            ),
            _PrioritySelector(
              value: filters.budgetPriority,
              onChanged: (priority) =>
                  onChanged(filters.copyWith(budgetPriority: priority)),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterCategorySection extends StatelessWidget {
  const _FilterCategorySection({
    required this.category,
    required this.filters,
    required this.onChanged,
  });

  final FilterCategory category;
  final DiscoverFilters filters;
  final ValueChanged<DiscoverFilters> onChanged;

  @override
  Widget build(BuildContext context) {
    final activeCount = category.fields.fold<int>(
      0,
      (count, field) =>
          count +
          (filters.selections[field]?.priority == FilterPriority.doesntMatter
              ? 0
              : filters.selections[field]?.values.length ?? 0),
    );

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.black, width: 3),
        boxShadow: const [
          BoxShadow(color: AppColors.black, offset: Offset(4, 4)),
        ],
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        collapsedShape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
        ),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: Text(
          '${category.title}${activeCount > 0 ? ' · $activeCount' : ''}',
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        subtitle: Text(category.description),
        children: [
          for (final field in category.fields)
            _FilterFieldSelector(
              field: field,
              selection: filters.selections[field] ?? FilterSelection(),
              onChanged: (selection) {
                final next = Map<FilterField, FilterSelection>.of(
                  filters.selections,
                );
                if (selection.values.isEmpty) {
                  next.remove(field);
                } else {
                  next[field] = selection;
                }
                onChanged(filters.copyWith(selections: next));
              },
            ),
        ],
      ),
    );
  }
}

class _FilterFieldSelector extends StatelessWidget {
  const _FilterFieldSelector({
    required this.field,
    required this.selection,
    required this.onChanged,
  });

  final FilterField field;
  final FilterSelection selection;
  final ValueChanged<FilterSelection> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(field.label, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in field.options)
                _FilterOptionButton(
                  label: option,
                  selected: selection.values.contains(option),
                  onPressed: () {
                    final nextValues = Set<String>.of(selection.values);
                    if (!nextValues.add(option)) {
                      nextValues.remove(option);
                    }
                    onChanged(
                      selection.copyWith(
                        values: nextValues,
                        priority:
                            selection.priority == FilterPriority.doesntMatter
                            ? FilterPriority.prefer
                            : selection.priority,
                      ),
                    );
                  },
                ),
            ],
          ),
          if (selection.values.isNotEmpty) ...[
            const SizedBox(height: 8),
            _PrioritySelector(
              value: selection.priority,
              onChanged: (priority) =>
                  onChanged(selection.copyWith(priority: priority)),
            ),
          ],
        ],
      ),
    );
  }
}

class _PrioritySelector extends StatelessWidget {
  const _PrioritySelector({required this.value, required this.onChanged});

  final FilterPriority value;
  final ValueChanged<FilterPriority> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final priority in FilterPriority.values)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 6),
              child: _FilterOptionButton(
                label: switch (priority) {
                  FilterPriority.mustHave => 'MUST HAVE',
                  FilterPriority.prefer => 'PREFER',
                  FilterPriority.doesntMatter => 'ANY',
                },
                selected: value == priority,
                minHeight: 40,
                onPressed: () => onChanged(priority),
              ),
            ),
          ),
      ],
    );
  }
}

class _FilterOptionButton extends StatelessWidget {
  const _FilterOptionButton({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.minHeight = 44,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onPressed,
        child: Container(
          constraints: BoxConstraints(minHeight: minHeight),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.yellow : AppColors.white,
            border: Border.all(color: AppColors.black, width: 2),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: AppColors.black,
                      offset: Offset(2, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.description,
    required this.child,
  });

  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.black, width: 3),
        boxShadow: const [
          BoxShadow(color: AppColors.black, offset: Offset(4, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(description, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
