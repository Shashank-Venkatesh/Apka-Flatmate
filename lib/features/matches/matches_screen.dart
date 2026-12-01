import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/neubrutalist.dart';
import '../../data/demo/demo_profiles.dart';

class MatchesScreen extends StatelessWidget {
  const MatchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.yellow,
            border: Border.all(color: AppColors.black, width: 3),
            boxShadow: const [
              BoxShadow(color: AppColors.blue, offset: Offset(6, 6)),
            ],
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'IT’S MUTUAL!',
                style: TextStyle(
                  fontSize: 32,
                  height: 1.05,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
              ),
              SizedBox(height: 8),
              Text('You both think living together might be a good idea.'),
            ],
          ),
        ),
        const SizedBox(height: 22),
        ...demoProfiles
            .take(2)
            .map(
              (profile) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: NBCard(
                  color: AppColors.white,
                  child: Row(
                    children: [
                      Container(
                        width: 74,
                        height: 74,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.orange,
                          border: Border.all(color: AppColors.black, width: 3),
                        ),
                        child: Text(
                          profile.avatar,
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.name,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(profile.job),
                            const SizedBox(height: 8),
                            LifestyleTag(
                              '${profile.compatibility}% COMPATIBLE',
                              color: AppColors.green,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }
}
