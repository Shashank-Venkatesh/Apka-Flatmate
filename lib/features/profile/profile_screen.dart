import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/neubrutalist.dart';
import '../discover/filtering/discover_filters.dart';
import 'profile_data.dart';
import 'profile_state.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider);

    return profile.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => _ProfileLoadError(
        message: 'Your profile could not be loaded: $error',
        onRetry: () => ref.invalidate(profileControllerProvider),
      ),
      data: (data) => ListView(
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
                  child: Text(
                    data.avatarInitial,
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${data.fullName.toUpperCase()}, ${data.age}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text('${data.profession} · ${data.preferredLocation}'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: data.completionPercentage / 100,
                        minHeight: 12,
                        backgroundColor: AppColors.white,
                        color: AppColors.green,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${data.completionPercentage}%',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Completion: 80% required details and 20% lifestyle and expectations.',
                    style: TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _ProfileSection(
            title: 'YOUR DETAILS',
            items: [
              'Preferred location: ${data.preferredLocation}',
              'Budget: ₹${data.monthlyBudget} / month',
              'Move-in: ${data.expectedMoveInLabel}',
            ],
            color: AppColors.white,
          ),
          const SizedBox(height: 14),
          _ProfileSection(
            title: 'LIFESTYLE',
            items: [
              for (final field in FilterField.values)
                for (final option
                    in (data.lifestyle[field] ?? const <String>{}))
                  '${field.label}: $option',
            ],
            color: AppColors.blue,
          ),
          const SizedBox(height: 14),
          _ProfileSection(
            title: 'FLATMATE EXPECTATIONS',
            items: [
              for (final expectation in ProfileExpectation.values)
                for (final option
                    in (data.expectations[expectation] ?? const <String>{}))
                  '${expectation.label}: $option',
            ],
            color: AppColors.orange,
          ),
          const SizedBox(height: 18),
          NBButton(
            label: 'EDIT PROFILE',
            onPressed: () => context.push('/profile/edit'),
          ),
          const SizedBox(height: 10),
          NBButton(
            label: 'EDIT LIFESTYLE',
            color: AppColors.white,
            onPressed: () => context.push('/profile/preferences'),
          ),
          const SizedBox(height: 10),
          const Text(
            'Profile data is saved on this device only. Profile picture editing is not available yet.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ProfileLoadError extends StatelessWidget {
  const _ProfileLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            NBButton(label: 'TRY AGAIN', onPressed: onRetry),
          ],
        ),
      ),
    );
  }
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
          if (items.isEmpty)
            const Text('No preferences added yet.')
          else
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
