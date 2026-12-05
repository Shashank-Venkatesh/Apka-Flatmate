import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'profile_data.dart';

abstract interface class ProfileRepository {
  Future<ProfileData> load();

  Future<void> save(ProfileData profile);
}

class SharedPreferencesProfileRepository implements ProfileRepository {
  static const storageKey = 'profile.data.v1';

  @override
  Future<ProfileData> load() async {
    final preferences = await SharedPreferences.getInstance();
    final storedProfile = preferences.getString(storageKey);
    if (storedProfile == null) return ProfileData.demo();

    final decoded = jsonDecode(storedProfile);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Saved profile must be a JSON object.');
    }
    return ProfileData.fromJson(decoded);
  }

  @override
  Future<void> save(ProfileData profile) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      storageKey,
      jsonEncode(profile.toJson()),
    );
    if (!saved) {
      throw StateError('The profile could not be saved on this device.');
    }
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => SharedPreferencesProfileRepository(),
);
