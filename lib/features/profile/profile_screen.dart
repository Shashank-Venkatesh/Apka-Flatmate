import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/neubrutalist.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const Text(
          'MY PROFILE',
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 16),
        NBCard(
          color: AppColors.yellow,
          child: Column(
            children: [
              Container(
                width: 112,
                height: 112,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.orange,
                  border: Border.all(color: AppColors.black, width: 4),
                ),
                child: const Text(
                  'S',
                  style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'SHASHANK, 24',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
              ),
              const Text('Product · Chennai'),
              const SizedBox(height: 12),
              const Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: 0.82,
                      minHeight: 12,
                      backgroundColor: AppColors.white,
                      color: AppColors.green,
                    ),
                  ),
                  SizedBox(width: 10),
                  Text('82%', style: TextStyle(fontWeight: FontWeight.w900)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const _ProfileSection(
          title: 'YOUR DETAILS',
          items: [
            'Preferred location: Chennai',
            'Budget: ₹12,000 / month',
            'Move-in: Next month',
          ],
          color: AppColors.white,
        ),
        const SizedBox(height: 14),
        const _ProfileSection(
          title: 'LIFESTYLE',
          items: ['Non-smoker', 'Night owl', 'Clean weekly', 'Work from home'],
          color: AppColors.blue,
        ),
        const SizedBox(height: 14),
        const _ProfileSection(
          title: 'FLATMATE EXPECTATIONS',
          items: [
            'Respect privacy',
            'Split bills fairly',
            'Occasional guests',
            'Talk before commitment',
          ],
          color: AppColors.orange,
        ),
        const SizedBox(height: 18),
        NBButton(label: 'EDIT PROFILE', onPressed: _noop),
        const SizedBox(height: 10),
        NBButton(
          label: 'EDIT LIFESTYLE',
          color: AppColors.white,
          onPressed: _noop,
        ),
      ],
    );
  }

  static void _noop() {}
}

class _ProfileSection extends StatelessWidget {
  const _ProfileSection({
    required this.title,
    required this.items,
    required this.color,
  });
  final String title;
  final List<String> items;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return NBCard(
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                children: [
                  const Icon(Icons.check, size: 18),
                  const SizedBox(width: 7),
                  Expanded(child: Text(item)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
