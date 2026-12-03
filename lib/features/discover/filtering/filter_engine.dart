import '../../../data/demo/demo_profiles.dart';
import 'discover_filters.dart';

List<FilterLocation> availableFilterLocations(Iterable<DemoProfile> profiles) {
  final locations = <String, FilterLocation>{};

  void add(String kind, String value, String parent) {
    final normalized = value.trim().toLowerCase();
    if (normalized.isEmpty) return;
    final id = '$kind:$normalized';
    locations.putIfAbsent(
      id,
      () => FilterLocation(
        id: id,
        label: value,
        kind: kind,
        searchText: '$value $kind $parent'.toLowerCase(),
      ),
    );
  }

  for (final profile in profiles) {
    add('country', profile.country, '');
    add('state', profile.state, profile.country);
    add('city', profile.city, profile.state);
    if (profile.locality.isNotEmpty) {
      add('locality', profile.locality, profile.city);
    }
  }

  final ordered = locations.values.toList()
    ..sort((a, b) {
      final byKind = a.kind.compareTo(b.kind);
      return byKind != 0 ? byKind : a.label.compareTo(b.label);
    });
  return ordered;
}

List<DemoProfile> filterAndRankProfiles(
  Iterable<DemoProfile> profiles,
  DiscoverFilters filters,
) {
  final ranked = <({DemoProfile profile, int score, int index})>[];
  var index = 0;

  for (final profile in profiles) {
    if (_matchesMustHaves(profile, filters)) {
      ranked.add((
        profile: profile,
        score: _preferenceScore(profile, filters),
        index: index,
      ));
    }
    index++;
  }

  ranked.sort((a, b) {
    final byScore = b.score.compareTo(a.score);
    return byScore != 0 ? byScore : a.index.compareTo(b.index);
  });
  return ranked.map((entry) => entry.profile).toList(growable: false);
}

bool _matchesMustHaves(DemoProfile profile, DiscoverFilters filters) {
  if (filters.locationPriority == FilterPriority.mustHave &&
      filters.locations.isNotEmpty &&
      !_profileLocationIds(profile).any(filters.locations.contains)) {
    return false;
  }

  if (filters.budgetEnabled &&
      filters.budgetPriority == FilterPriority.mustHave) {
    final budget = profile.monthlyBudget;
    if (budget == null ||
        budget < filters.minimumBudget ||
        budget > filters.maximumBudget) {
      return false;
    }
  }

  for (final entry in filters.selections.entries) {
    if (entry.value.priority != FilterPriority.mustHave ||
        entry.value.values.isEmpty) {
      continue;
    }
    final candidateValues = profile.traits[entry.key];
    if (candidateValues == null ||
        !candidateValues.any(entry.value.values.contains)) {
      return false;
    }
  }
  return true;
}

int _preferenceScore(DemoProfile profile, DiscoverFilters filters) {
  var score = 0;
  if (filters.locationPriority == FilterPriority.prefer &&
      filters.locations.isNotEmpty &&
      _profileLocationIds(profile).any(filters.locations.contains)) {
    score++;
  }
  if (filters.budgetEnabled &&
      filters.budgetPriority == FilterPriority.prefer &&
      profile.monthlyBudget != null &&
      profile.monthlyBudget! >= filters.minimumBudget &&
      profile.monthlyBudget! <= filters.maximumBudget) {
    score++;
  }
  for (final entry in filters.selections.entries) {
    if (entry.value.priority == FilterPriority.prefer &&
        entry.value.values.isNotEmpty &&
        profile.traits[entry.key]?.any(entry.value.values.contains) == true) {
      score++;
    }
  }
  return score;
}

Set<String> _profileLocationIds(DemoProfile profile) {
  return {
    'country:${profile.country.trim().toLowerCase()}',
    'state:${profile.state.trim().toLowerCase()}',
    'city:${profile.city.trim().toLowerCase()}',
    if (profile.locality.isNotEmpty)
      'locality:${profile.locality.trim().toLowerCase()}',
  };
}
