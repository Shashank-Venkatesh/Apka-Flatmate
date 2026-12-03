enum FilterPriority { mustHave, prefer, doesntMatter }

extension FilterPriorityLabel on FilterPriority {
  String get label => switch (this) {
    FilterPriority.mustHave => 'MUST HAVE',
    FilterPriority.prefer => 'PREFER',
    FilterPriority.doesntMatter => "DOESN'T MATTER",
  };
}

enum FilterCategory {
  accommodation,
  lifestyleHabits,
  cleaningRoutine,
  socialLifestyle,
  foodAndCooking,
  workAndSleep,
  livingExpectations,
}

extension FilterCategoryDetails on FilterCategory {
  String get title => switch (this) {
    FilterCategory.accommodation => 'ACCOMMODATION',
    FilterCategory.lifestyleHabits => 'LIFESTYLE HABITS',
    FilterCategory.cleaningRoutine => 'CLEANLINESS & DAILY ROUTINE',
    FilterCategory.socialLifestyle => 'SOCIAL LIFESTYLE',
    FilterCategory.foodAndCooking => 'FOOD & COOKING',
    FilterCategory.workAndSleep => 'WORK & SLEEP SCHEDULE',
    FilterCategory.livingExpectations => 'LIVING EXPECTATIONS',
  };

  String get description => switch (this) {
    FilterCategory.accommodation =>
      'Choose the kind of living arrangement that suits you.',
    FilterCategory.lifestyleHabits => 'Choose habits you are comfortable with in a flatmate. This never infers your own habits.',
    FilterCategory.cleaningRoutine =>
      'Set expectations for cleaning and daily routines.',
    FilterCategory.socialLifestyle =>
      'Find a balance that feels right at home.',
    FilterCategory.foodAndCooking =>
      'Match food preferences and kitchen routines.',
    FilterCategory.workAndSleep => 'Choose compatible work and sleep routines.',
    FilterCategory.livingExpectations =>
      'Set expectations for pets, noise, privacy, and shared tasks.',
  };

  List<FilterField> get fields => FilterField.values
      .where((field) => field.category == this)
      .toList(growable: false);
}

enum FilterField {
  accommodation,
  roomPreference,
  propertyRequirements,
  smoking,
  alcohol,
  vaping,
  cleaningFrequency,
  cleaningExpectations,
  sleepSchedule,
  personality,
  socialActivities,
  guestFrequency,
  guestPreferences,
  foodPreferences,
  cooking,
  kitchenExpectations,
  workMode,
  workPreferences,
  pets,
  noise,
  privacy,
  sharedResponsibilities,
}

extension FilterFieldDetails on FilterField {
  FilterCategory get category => switch (this) {
    FilterField.accommodation ||
    FilterField.roomPreference ||
    FilterField.propertyRequirements => FilterCategory.accommodation,
    FilterField.smoking ||
    FilterField.alcohol ||
    FilterField.vaping => FilterCategory.lifestyleHabits,
    FilterField.cleaningFrequency ||
    FilterField.cleaningExpectations => FilterCategory.cleaningRoutine,
    FilterField.personality ||
    FilterField.socialActivities ||
    FilterField.guestFrequency ||
    FilterField.guestPreferences => FilterCategory.socialLifestyle,
    FilterField.foodPreferences ||
    FilterField.cooking ||
    FilterField.kitchenExpectations => FilterCategory.foodAndCooking,
    FilterField.sleepSchedule ||
    FilterField.workMode ||
    FilterField.workPreferences => FilterCategory.workAndSleep,
    FilterField.pets ||
    FilterField.noise ||
    FilterField.privacy ||
    FilterField.sharedResponsibilities => FilterCategory.livingExpectations,
  };

  String get label => switch (this) {
    FilterField.accommodation => 'Looking for',
    FilterField.roomPreference => 'Room preference',
    FilterField.propertyRequirements => 'Property requirements',
    FilterField.smoking => 'Smoking',
    FilterField.alcohol => 'Alcohol',
    FilterField.vaping => 'Vaping',
    FilterField.cleaningFrequency => 'Cleaning frequency',
    FilterField.cleaningExpectations => 'Cleaning expectations',
    FilterField.sleepSchedule => 'Sleeping schedule',
    FilterField.personality => 'Personality',
    FilterField.socialActivities => 'Social activities',
    FilterField.guestFrequency => 'Guests',
    FilterField.guestPreferences => 'Guest expectations',
    FilterField.foodPreferences => 'Food preferences',
    FilterField.cooking => 'Cooking',
    FilterField.kitchenExpectations => 'Kitchen expectations',
    FilterField.workMode => 'Work mode',
    FilterField.workPreferences => 'Work environment',
    FilterField.pets => 'Pets',
    FilterField.noise => 'Noise',
    FilterField.privacy => 'Privacy',
    FilterField.sharedResponsibilities => 'Shared responsibilities',
  };

  List<String> get options => switch (this) {
    FilterField.accommodation => const [
      'A flatmate',
      'A room in an existing flat',
      'A flat to share',
      'A place to rent together',
    ],
    FilterField.roomPreference => const [
      'Private room',
      'Shared room',
      'No preference',
    ],
    FilterField.propertyRequirements => const [
      'Furnished',
      'Semi-furnished',
      'Unfurnished',
      'Attached bathroom',
      'Parking',
      'Balcony',
      'AC',
      'Washing machine',
      'Kitchen access',
      'Pet-friendly',
    ],
    FilterField.smoking || FilterField.vaping => const [
      'Never',
      'Occasionally',
      'Regularly',
      'Prefer not to disclose',
    ],
    FilterField.alcohol => const [
      'Never',
      'Socially',
      'Occasionally',
      'Frequently',
      'Prefer not to disclose',
    ],
    FilterField.cleaningFrequency => const [
      'Daily',
      'Multiple times a week',
      'Weekly',
      'Occasionally',
      'When necessary',
    ],
    FilterField.cleaningExpectations => const [
      'Personal room',
      'Shared living area',
      'Kitchen',
      'Bathroom',
      'Dishes',
      'Shared responsibilities',
    ],
    FilterField.sleepSchedule => const [
      'Early bird',
      'Night owl',
      'Flexible',
      'Shift-based schedule',
    ],
    FilterField.personality => const ['Introverted', 'Balanced', 'Extroverted'],
    FilterField.socialActivities => const [
      'Mostly keeps to themselves',
      'Enjoys spending time with flatmates',
      'Likes socializing',
      'Prefers a quiet home',
    ],
    FilterField.guestFrequency => const [
      'Rarely',
      'Occasionally',
      'Frequently',
    ],
    FilterField.guestPreferences => const [
      'Comfortable with overnight guests',
      'Comfortable with friends visiting',
      'Wants advance notice',
      'Prefers no frequent visitors',
    ],
    FilterField.foodPreferences => const [
      'Vegetarian',
      'Non-vegetarian',
      'Vegan',
      'Eggetarian',
      'No preference',
    ],
    FilterField.cooking => const [
      'Cooks daily',
      'Cooks occasionally',
      'Orders food frequently',
      'Prefers shared cooking',
    ],
    FilterField.kitchenExpectations => const [
      'Shared groceries',
      'Separate groceries',
      'Shared kitchen',
      'Separate cooking arrangements',
    ],
    FilterField.workMode => const [
      'Work from home',
      'Office',
      'Hybrid',
      'Student',
      'Shift-based',
      'Flexible',
    ],
    FilterField.workPreferences => const [
      'Quiet working environment',
      'Comfortable with work calls at home',
      'Shared workspace',
      'Similar daily routines',
    ],
    FilterField.pets => const [
      'Has pets',
      'Comfortable with pets',
      'Prefers no pets',
      'No preference',
    ],
    FilterField.noise => const [
      'Complete silence',
      'Low noise',
      'Moderate noise',
      'Comfortable with music',
    ],
    FilterField.privacy => const [
      'Prefers personal space',
      'Comfortable socializing',
      'Balanced',
    ],
    FilterField.sharedResponsibilities => const [
      'Cleaning',
      'Groceries',
      'Cooking',
      'Dishes',
      'Bills',
      'Household supplies',
    ],
  };
}

class FilterSelection {
  FilterSelection({
    Set<String> values = const {},
    this.priority = FilterPriority.prefer,
  }) : values = Set.unmodifiable(values);

  final Set<String> values;
  final FilterPriority priority;

  FilterSelection copyWith({Set<String>? values, FilterPriority? priority}) {
    return FilterSelection(
      values: values ?? this.values,
      priority: priority ?? this.priority,
    );
  }
}

class DiscoverFilters {
  DiscoverFilters({
    Set<String> locations = const {},
    this.locationPriority = FilterPriority.prefer,
    this.minimumBudget = 5000,
    this.maximumBudget = 50000,
    this.budgetEnabled = false,
    this.budgetPriority = FilterPriority.prefer,
    Map<FilterField, FilterSelection> selections = const {},
  }) : locations = Set.unmodifiable(locations),
       selections = Map.unmodifiable(selections);

  final Set<String> locations;
  final FilterPriority locationPriority;
  final int minimumBudget;
  final int maximumBudget;
  final bool budgetEnabled;
  final FilterPriority budgetPriority;
  final Map<FilterField, FilterSelection> selections;

  int get activeFilterCount {
    var count = locationPriority == FilterPriority.doesntMatter
        ? 0
        : locations.length;
    if (budgetEnabled && budgetPriority != FilterPriority.doesntMatter) {
      count++;
    }
    for (final selection in selections.values) {
      if (selection.priority != FilterPriority.doesntMatter) {
        count += selection.values.length;
      }
    }
    return count;
  }

  bool get hasActiveFilters => activeFilterCount > 0;

  DiscoverFilters copyWith({
    Set<String>? locations,
    FilterPriority? locationPriority,
    int? minimumBudget,
    int? maximumBudget,
    bool? budgetEnabled,
    FilterPriority? budgetPriority,
    Map<FilterField, FilterSelection>? selections,
  }) {
    return DiscoverFilters(
      locations: locations ?? this.locations,
      locationPriority: locationPriority ?? this.locationPriority,
      minimumBudget: minimumBudget ?? this.minimumBudget,
      maximumBudget: maximumBudget ?? this.maximumBudget,
      budgetEnabled: budgetEnabled ?? this.budgetEnabled,
      budgetPriority: budgetPriority ?? this.budgetPriority,
      selections: selections ?? this.selections,
    );
  }

  DiscoverFilters withLocation(String locationId, {required bool selected}) {
    final next = Set<String>.of(locations);
    if (selected) {
      next.add(locationId);
    } else {
      next.remove(locationId);
    }
    return copyWith(locations: next);
  }

  DiscoverFilters withOption(
    FilterField field,
    String option, {
    required bool selected,
  }) {
    final next = Map<FilterField, FilterSelection>.of(selections);
    final current = next[field] ?? FilterSelection();
    final values = Set<String>.of(current.values);
    if (selected) {
      values.add(option);
    } else {
      values.remove(option);
    }
    if (values.isEmpty) {
      next.remove(field);
    } else {
      next[field] = current.copyWith(
        values: values,
        priority: current.priority == FilterPriority.doesntMatter
            ? FilterPriority.prefer
            : current.priority,
      );
    }
    return copyWith(selections: next);
  }

  DiscoverFilters withPriority(FilterField field, FilterPriority priority) {
    final current = selections[field];
    if (current == null) return this;
    return copyWith(
      selections: {
        ...selections,
        field: current.copyWith(priority: priority),
      },
    );
  }
}

class FilterLocation {
  const FilterLocation({
    required this.id,
    required this.label,
    required this.kind,
    required this.searchText,
  });

  final String id;
  final String label;
  final String kind;
  final String searchText;
}
