import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/neubrutalist.dart';
import '../../data/demo/demo_profiles.dart';
import 'discover_tour.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  int selected = 0;
  final _locationTourKey = GlobalKey(debugLabel: 'discover-tour-location');
  final _filtersTourKey = GlobalKey(debugLabel: 'discover-tour-filters');
  final _detailsTourKey = GlobalKey(debugLabel: 'discover-tour-details');
  final _actionsTourKey = GlobalKey(debugLabel: 'discover-tour-actions');

  @override
  Widget build(BuildContext context) {
    final profile = demoProfiles[selected];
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
                child: const Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'CHENNAI',
                      style: TextStyle(fontWeight: FontWeight.w800),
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
              child: IconButton(
                tooltip: 'Open filters',
                onPressed: () => _showFilters(context),
                icon: const Icon(Icons.tune),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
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
                          border: Border.all(color: AppColors.black, width: 4),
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
                          border: Border.all(color: AppColors.black, width: 3),
                        ),
                        child: Text(
                          '${profile.compatibility}% MATCH',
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
                      'WHY YOU MATCH',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    const _ReasonRow('Similar cleaning expectations'),
                    const _ReasonRow('Both prefer a quieter home'),
                    const _ReasonRow('Matching rent budget'),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          key: _actionsTourKey,
          children: [
            Expanded(
              child: NBButton(
                label: 'PASS',
                color: AppColors.red,
                onPressed: () => _nextProfile(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: NBButton(
                label: 'LIKE',
                color: AppColors.green,
                onPressed: () => _nextProfile(),
              ),
            ),
          ],
        ),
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

  void _nextProfile() {
    setState(() => selected = (selected + 1) % demoProfiles.length);
  }

  void _showFilters(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: AppColors.black, width: 4),
        borderRadius: BorderRadius.zero,
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'FILTER YOUR PEOPLE',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 14),
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                LifestyleTag('CHENNAI', color: AppColors.yellow),
                LifestyleTag('₹10K–15K'),
                LifestyleTag('CLEAN'),
                LifestyleTag('HYBRID / WFH'),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: NBButton(
                label: 'SHOW PEOPLE',
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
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

class _ReasonRow extends StatelessWidget {
  const _ReasonRow(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          const Icon(Icons.check_circle, size: 18),
          const SizedBox(width: 7),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
