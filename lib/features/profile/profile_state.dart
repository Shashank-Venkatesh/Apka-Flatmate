import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'profile_data.dart';
import 'profile_repository.dart';

class ProfileController extends AsyncNotifier<ProfileData> {
  @override
  Future<ProfileData> build() {
    return ref.watch(profileRepositoryProvider).load();
  }

  Future<void> save(ProfileData profile) async {
    await ref.read(profileRepositoryProvider).save(profile);
    state = AsyncData(profile);
  }
}

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, ProfileData>(
      ProfileController.new,
    );
