import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/demo/demo_profiles.dart';

abstract interface class DiscoverProfileRepository {
  List<DemoProfile> get profiles;
}

class DemoDiscoverProfileRepository implements DiscoverProfileRepository {
  const DemoDiscoverProfileRepository();

  @override
  List<DemoProfile> get profiles => demoProfiles;
}

final discoverProfileRepositoryProvider = Provider<DiscoverProfileRepository>(
  (ref) => const DemoDiscoverProfileRepository(),
);
