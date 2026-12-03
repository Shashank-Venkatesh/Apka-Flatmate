import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/neubrutalist.dart';
import 'discover_tour.dart';
import 'filtering/discover_filter_state.dart';
import 'filtering/discover_filters.dart';
import 'filtering/filter_engine.dart';
import 'filtering/discover_profile_repository.dart';
import 'filtering/quick_filter_sheet.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  int selected = 0;
  final _locationTourKey = GlobalKey(debugLabel: 'discover-tour-location');
  final _filtersTourKey = GlobalKey(debugLabel: 'discover-tour-filters');
  final _detailsTourKey = GlobalKey(debugLabel: 'discover-tour-details');
  final _actionsTourKey = GlobalKey(debugLabel: 'discover-tour-actions');

  @override
  Widget build(BuildContext context) {
    final appliedFilters = ref.watch(
      discoverFilterControllerProvider.select((state) => state.applied),
    );
    ref.listen(
      discoverFilterControllerProvider.select((state) => state.applied),
      (previous, next) {
        if (previous != next) setState(() => selected = 0);
      },
    );
    final profileData = ref.watch(discoverProfileRepositoryProvider).profiles;
    final profiles = filterAndRankProfiles(profileData, appliedFilters);
    final profile = profiles.isEmpty
        ? null
        : profiles[selected % profiles.length];
    final availableLocations = availableFilterLocations(profileData);
    final selectedLocations = availableLocations
        .where(
          (location) =>
              appliedFilters.locationPriority !=
                  FilterPriority.doesntMatter &&
              appliedFilters.locations.contains(location.id),
        )
        .map((location) => location.label.toUpperCase())
        .toList(growable: false);
    final locationLabel = selectedLocations.length == 1
        ? selectedLocations.single
        : selectedLocations.length > 1
        ? '${selectedLocations.length} LOCATIONS'
        : 'CHENNAI';
    final discoverContent = ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'APKAFLATMATE',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
            ),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.yellow,
                border: Border.all(color: AppColors.black, width: 3),
              ),
              child: const Icon(Icons.notifications_none),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'YOUR NEXT\nFLATMATE?',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 8),
        const Text('People who might fit your lifestyle.'),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Container(
                key: _locationTourKey,
                height: 48,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  border: Border.all(color: AppColors.black, width: 3),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      locationLabel,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              key: _filtersTourKey,
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.blue,
                border: Border.all(color: AppColors.black, width: 3),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    tooltip: 'Open filters',
                    onPressed: () => _showFilters(context),
                    icon: const Icon(Icons.tune),
                  ),
                  if (appliedFilters.activeFilterCount > 0)
                    Positioned(
                      right: -7,
                      top: -7,
                      child: Container(
                        width: 21,
                        height: 21,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.yellow,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.black, width: 2),
                        ),
                        child: Text(
                          '${appliedFilters.activeFilterCount}',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (profile == null)
          _EmptyDiscoverState(
            onEditFilters: () => _showFilters(context),
            onClearFilters: () {
              ref
                  .read(discoverFilterControllerProvider.notifier)
                  .clearApplied();
            },
          )
        else
          NBCard(
            padding: EdgeInsets.zero,
            color: AppColors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 210,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.blue,
                    border: Border(
                      bottom: BorderSide(color: AppColors.black, width: 3),
                    ),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Container(
                          width: 116,
                          height: 116,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.yellow,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.black,
                              width: 4,
                            ),
                          ),
                          child: Text(
                            profile.avatar,
                            style: const TextStyle(
                              fontSize: 52,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 12,
                        top: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.green,
                            border: Border.all(
                              color: AppColors.black,
                              width: 3,
                            ),
                          ),
                          child: Text(
                            'SAMPLE PROFILE',
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${profile.name.toUpperUpper}, ${profile.age}',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${profile.job} · ${profile.location}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      KeyedSubtree(
                        key: const ValueKey('discover-tour-profile-details'),
                        child: Column(
                          key: _detailsTourKey,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _InfoChip(
                                    icon: Icons.payments_outlined,
                                    text: profile.budget,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _InfoChip(
                                    icon: Icons.calendar_month,
                                    text: profile.moveIn,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 7,
                              runSpacing: 7,
                              children: profile.tags
                                  .map((tag) => LifestyleTag(tag))
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(profile.bio),
                      const SizedBox(height: 14),
                      const Text(
                        'ABOUT THIS PROFILE',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Sample profile details are for filter demonstrations. Compatibility scoring is not available yet.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (profile != null) ...[
          const SizedBox(height: 18),
          Row(
            key: _actionsTourKey,
            children: [
              Expanded(
                child: NBButton(
                  label: 'PASS',
                  color: AppColors.red,
                  onPressed: () => _nextProfile(profiles.length),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NBButton(
                  label: 'LIKE',
                  color: AppColors.green,
                  onPressed: () => _nextProfile(profiles.length),
                ),
              ),
            ],
          ),
        ],
      ],
    );
    return DiscoverTour(
      targetKeys: [
        _locationTourKey,
        _filtersTourKey,
        _detailsTourKey,
        _actionsTourKey,
      ],
      child: discoverContent,
    );
  }

  void _nextProfile(int resultCount) {
    if (resultCount == 0) return;
    setState(() => selected = (selected + 1) % resultCount);
  }

  Future<void> _showFilters(BuildContext context) async {
    final action = await showDiscoverQuickFilters(context: context, ref: ref);
    if (!mounted) return;
    if (action == QuickFilterAction.advanced) {
      await context.push('/discover/filters');
    } else if (action == null) {
      ref.read(discoverFilterControllerProvider.notifier).applyDraft();
    }
  }
}

extension on String {
  String get toUpperUpper => toUpperCase();
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.paper,
        border: Border.all(color: AppColors.black, width: 2),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyDiscoverState extends StatelessWidget {
  const _EmptyDiscoverState({
    required this.onEditFilters,
    required this.onClearFilters,
  });

  final VoidCallback onEditFilters;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    return NBCard(
      color: AppColors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'NO FLATMATES FOUND!',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'Your filters might be a little too specific. Try adjusting your preferences.',
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: NBButton(label: 'EDIT FILTERS', onPressed: onEditFilters),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: NBButton(
              label: 'CLEAR ALL FILTERS',
              color: AppColors.orange,
              onPressed: onClearFilters,
            ),
          ),
        ],
      ),
    );
  }
}
