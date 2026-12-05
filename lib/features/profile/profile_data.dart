import '../../features/discover/filtering/discover_filters.dart';

enum ProfileExpectation {
  privacy,
  billSplitting,
  guestPreferences,
  communication,
}

extension ProfileExpectationDetails on ProfileExpectation {
  String get label => switch (this) {
    ProfileExpectation.privacy => 'Privacy',
    ProfileExpectation.billSplitting => 'Bill splitting',
    ProfileExpectation.guestPreferences => 'Guest preferences',
    ProfileExpectation.communication => 'Communication',
  };

  List<String> get options => switch (this) {
    ProfileExpectation.privacy => const [
      'Respect privacy',
      'Check in before entering personal space',
      'Open and social at home',
    ],
    ProfileExpectation.billSplitting => const [
      'Split bills fairly',
      'Split by usage',
      'Discuss bills case by case',
    ],
    ProfileExpectation.guestPreferences => const [
      'Occasional guests',
      'Advance notice for guests',
      'Comfortable with overnight guests',
      'Prefer no overnight guests',
    ],
    ProfileExpectation.communication => const [
      'Talk before commitment',
      'Discuss important decisions first',
      'Keep communication direct',
    ],
  };

  bool get allowsMultipleValues => this == ProfileExpectation.guestPreferences;
}

extension ProfilePreferenceDetails on FilterField {
  bool get allowsMultipleProfileValues => const {
    FilterField.propertyRequirements,
    FilterField.cleaningExpectations,
    FilterField.socialActivities,
    FilterField.guestPreferences,
    FilterField.workPreferences,
    FilterField.sharedResponsibilities,
  }.contains(this);
}

class ProfileData {
  ProfileData({
    required this.fullName,
    required this.age,
    required this.profession,
    required this.preferredLocation,
    required this.monthlyBudget,
    required this.expectedMoveInDate,
    Map<FilterField, Set<String>> lifestyle = const {},
    Map<ProfileExpectation, Set<String>> expectations = const {},
  }) : lifestyle = Map.unmodifiable({
         for (final entry in lifestyle.entries)
           entry.key: Set<String>.unmodifiable(entry.value),
       }),
       expectations = Map.unmodifiable({
         for (final entry in expectations.entries)
           entry.key: Set<String>.unmodifiable(entry.value),
       });

  final String fullName;
  final int age;
  final String profession;
  final String preferredLocation;
  final int monthlyBudget;
  final DateTime expectedMoveInDate;
  final Map<FilterField, Set<String>> lifestyle;
  final Map<ProfileExpectation, Set<String>> expectations;

  String get avatarInitial {
    final trimmedName = fullName.trim();
    return trimmedName.isEmpty
        ? '?'
        : trimmedName.substring(0, 1).toUpperCase();
  }

  String get expectedMoveInLabel {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[expectedMoveInDate.month - 1]} '
        '${expectedMoveInDate.day}, ${expectedMoveInDate.year}';
  }

  int get completionPercentage {
    final requiredFields = [
      fullName.trim().isNotEmpty,
      age > 0,
      profession.trim().isNotEmpty,
      preferredLocation.trim().isNotEmpty,
      monthlyBudget > 0,
      expectedMoveInDate.year > 0,
    ];
    final optionalFields = [
      for (final field in FilterField.values)
        lifestyle[field]?.isNotEmpty ?? false,
      for (final field in ProfileExpectation.values)
        expectations[field]?.isNotEmpty ?? false,
    ];
    final requiredRatio =
        requiredFields.where((isComplete) => isComplete).length /
        requiredFields.length;
    final optionalRatio =
        optionalFields.where((isComplete) => isComplete).length /
        optionalFields.length;
    return ((requiredRatio * 0.8 + optionalRatio * 0.2) * 100).round();
  }

  factory ProfileData.demo() {
    return ProfileData(
      fullName: 'Shashank',
      age: 24,
      profession: 'Product',
      preferredLocation: 'Chennai',
      monthlyBudget: 12000,
      expectedMoveInDate: DateTime(2027, 1, 1),
      lifestyle: {
        FilterField.smoking: {'Never'},
        FilterField.sleepSchedule: {'Night owl'},
        FilterField.cleaningFrequency: {'Weekly'},
        FilterField.workMode: {'Work from home'},
      },
      expectations: {
        ProfileExpectation.privacy: {'Respect privacy'},
        ProfileExpectation.billSplitting: {'Split bills fairly'},
        ProfileExpectation.guestPreferences: {'Occasional guests'},
        ProfileExpectation.communication: {'Talk before commitment'},
      },
    );
  }

  ProfileData copyWith({
    String? fullName,
    int? age,
    String? profession,
    String? preferredLocation,
    int? monthlyBudget,
    DateTime? expectedMoveInDate,
    Map<FilterField, Set<String>>? lifestyle,
    Map<ProfileExpectation, Set<String>>? expectations,
  }) {
    return ProfileData(
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
      profession: profession ?? this.profession,
      preferredLocation: preferredLocation ?? this.preferredLocation,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      expectedMoveInDate: expectedMoveInDate ?? this.expectedMoveInDate,
      lifestyle: lifestyle ?? this.lifestyle,
      expectations: expectations ?? this.expectations,
    );
  }

  Map<String, Object> toJson() {
    return {
      'fullName': fullName,
      'age': age,
      'profession': profession,
      'preferredLocation': preferredLocation,
      'monthlyBudget': monthlyBudget,
      'expectedMoveInDate': expectedMoveInDate.toIso8601String(),
      'lifestyle': {
        for (final entry in lifestyle.entries)
          entry.key.name: (entry.value.toList()..sort()),
      },
      'expectations': {
        for (final entry in expectations.entries)
          entry.key.name: (entry.value.toList()..sort()),
      },
    };
  }

  factory ProfileData.fromJson(Map<String, dynamic> json) {
    return ProfileData(
      fullName: _readString(json, 'fullName'),
      age: _readInt(json, 'age'),
      profession: _readString(json, 'profession'),
      preferredLocation: _readString(json, 'preferredLocation'),
      monthlyBudget: _readInt(json, 'monthlyBudget'),
      expectedMoveInDate: DateTime.parse(
        _readString(json, 'expectedMoveInDate'),
      ),
      lifestyle: _decodeSelections<FilterField>(
        json['lifestyle'],
        FilterField.values.byName,
        'lifestyle',
      ),
      expectations: _decodeSelections<ProfileExpectation>(
        json['expectations'],
        ProfileExpectation.values.byName,
        'expectations',
      ),
    );
  }
}

Map<T, Set<String>> _decodeSelections<T>(
  Object? raw,
  T Function(String) parseKey,
  String fieldName,
) {
  if (raw is! Map<String, dynamic>) {
    throw FormatException('Profile $fieldName must be an object.');
  }
  return {
    for (final entry in raw.entries)
      parseKey(entry.key): _decodeStringSet(entry.value, fieldName),
  };
}

Set<String> _decodeStringSet(Object? raw, String fieldName) {
  if (raw is! List<dynamic> || raw.any((value) => value is! String)) {
    throw FormatException('Profile $fieldName entries must be string lists.');
  }
  return raw.cast<String>().toSet();
}

String _readString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String) {
    throw FormatException('Profile field "$key" must be a string.');
  }
  return value;
}

int _readInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! int) {
    throw FormatException('Profile field "$key" must be an integer.');
  }
  return value;
}
