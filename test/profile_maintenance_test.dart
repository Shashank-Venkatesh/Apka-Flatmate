import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:apka_flatmate/features/discover/filtering/discover_filters.dart';
import 'package:apka_flatmate/features/profile/profile_data.dart';
import 'package:apka_flatmate/features/profile/profile_edit_screen.dart';
import 'package:apka_flatmate/features/profile/profile_preferences_screen.dart';
import 'package:apka_flatmate/features/profile/profile_repository.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'profile data persists and reloads all editable fields and preferences',
    () async {
      final repository = SharedPreferencesProfileRepository();
      final profile = ProfileData.demo().copyWith(
        fullName: 'Alex Example',
        preferredLocation: 'Bengaluru',
        monthlyBudget: 18000,
        lifestyle: {
          FilterField.smoking: {'Never'},
          FilterField.workMode: {'Hybrid'},
        },
        expectations: {
          ProfileExpectation.privacy: {'Respect privacy'},
          ProfileExpectation.guestPreferences: {
            'Occasional guests',
            'Advance notice for guests',
          },
        },
      );

      await repository.save(profile);
      final loaded = await repository.load();

      expect(loaded.fullName, 'Alex Example');
      expect(loaded.preferredLocation, 'Bengaluru');
      expect(loaded.monthlyBudget, 18000);
      expect(loaded.expectedMoveInDate, profile.expectedMoveInDate);
      expect(loaded.lifestyle[FilterField.workMode], {'Hybrid'});
      expect(loaded.expectations[ProfileExpectation.guestPreferences], {
        'Occasional guests',
        'Advance notice for guests',
      });
    },
  );

  test('completion recalculates from present profile data', () {
    final profile = ProfileData.demo();
    final withoutPreferences = profile.copyWith(
      lifestyle: const {},
      expectations: const {},
    );
    final withMissingDetails = withoutPreferences.copyWith(fullName: '');

    expect(profile.completionPercentage, greaterThan(0));
    expect(
      withoutPreferences.completionPercentage,
      lessThan(profile.completionPercentage),
    );
    expect(
      withMissingDetails.completionPercentage,
      lessThan(withoutPreferences.completionPercentage),
    );
  });

  test('malformed persisted profile reports a parsing failure', () async {
    SharedPreferences.setMockInitialValues({
      SharedPreferencesProfileRepository.storageKey: '{"fullName": 5}',
    });
    final repository = SharedPreferencesProfileRepository();

    expect(repository.load, throwsFormatException);
  });

  testWidgets('profile form validates and saves updated details', (
    tester,
  ) async {
    final router = _createProfileRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('OPEN PROFILE EDITOR'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('profile-age')));
    await tester.enterText(find.byKey(const ValueKey('profile-age')), '17');
    await tester.ensureVisible(find.text('SAVE CHANGES'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SAVE CHANGES'));
    await tester.pumpAndSettle();
    expect(find.text('Age must be between 18 and 100.'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('profile-name')));
    await tester.enterText(
      find.byKey(const ValueKey('profile-name')),
      'Sam Example',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('profile-age')));
    await tester.enterText(find.byKey(const ValueKey('profile-age')), '29');
    await tester.ensureVisible(find.byKey(const ValueKey('profile-location')));
    await tester.enterText(
      find.byKey(const ValueKey('profile-location')),
      'Bengaluru',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('profile-budget')));
    await tester.enterText(
      find.byKey(const ValueKey('profile-budget')),
      '22000',
    );
    await tester.ensureVisible(find.text('SAVE CHANGES'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SAVE CHANGES'));
    await tester.pumpAndSettle();

    final saved = await SharedPreferencesProfileRepository().load();
    expect(saved.fullName, 'Sam Example');
    expect(saved.age, 29);
    expect(saved.preferredLocation, 'Bengaluru');
    expect(saved.monthlyBudget, 22000);
    expect(saved.lifestyle[FilterField.smoking], {'Never'});
    expect(find.text('PROFILE HOME'), findsOneWidget);
  });

  testWidgets('backing out of the date picker keeps the selected date', (
    tester,
  ) async {
    final router = _createProfileRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('OPEN PROFILE EDITOR'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('MOVE-IN DATE · January 1, 2027'));
    await tester.tap(find.text('MOVE-IN DATE · January 1, 2027'));
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initialDate = DateTime(2027, 1, 1).isBefore(today)
        ? today
        : DateTime(2027, 1, 1);
    var selectedDate = DateTime(initialDate.year, initialDate.month, 15);
    if (!selectedDate.isAfter(initialDate)) {
      selectedDate = DateTime(initialDate.year, initialDate.month + 1, 15);
      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    final selectedLabel =
        'MOVE-IN DATE · ${_formatExpectedMoveInDate(selectedDate)}';
    expect(find.text(selectedLabel), findsOneWidget);

    await tester.tap(find.text(selectedLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.text('16'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CANCEL').last);
    await tester.pumpAndSettle();
    expect(find.text(selectedLabel), findsOneWidget);

    await tester.tap(find.text(selectedLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text(selectedLabel), findsOneWidget);

    await tester.ensureVisible(find.text('SAVE CHANGES'));
    await tester.tap(find.text('SAVE CHANGES'));
    await tester.pumpAndSettle();
    expect(
      (await SharedPreferencesProfileRepository().load()).expectedMoveInDate,
      selectedDate,
    );
  });

  testWidgets('preference editor saves multiple preferences', (tester) async {
    final router = _createProfileRouter();
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('OPEN PREFERENCES'));
    await tester.pumpAndSettle();

    final hybrid = find.text('Hybrid');
    await tester.scrollUntilVisible(
      hybrid,
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(hybrid);

    final billOption = find.text('Discuss bills case by case');
    await tester.scrollUntilVisible(
      billOption,
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(billOption);
    final saveButton = find.text('SAVE PREFERENCES');
    await tester.scrollUntilVisible(
      saveButton,
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('SAVE PREFERENCES'));
    await tester.pumpAndSettle();

    final saved = await SharedPreferencesProfileRepository().load();
    expect(saved.fullName, 'Shashank');
    expect(saved.lifestyle[FilterField.workMode], {'Hybrid'});
    expect(saved.expectations[ProfileExpectation.billSplitting], {
      'Discuss bills case by case',
    });
  });
}

String _formatExpectedMoveInDate(DateTime date) {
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
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

GoRouter _createProfileRouter() {
  return GoRouter(
    initialLocation: '/profile-home',
    routes: [
      GoRoute(
        path: '/profile-home',
        builder: (context, state) => Scaffold(
          body: Column(
            children: [
              TextButton(
                onPressed: () => context.push('/profile-edit'),
                child: const Text('OPEN PROFILE EDITOR'),
              ),
              TextButton(
                onPressed: () => context.push('/profile-preferences'),
                child: const Text('OPEN PREFERENCES'),
              ),
              const Text('PROFILE HOME'),
            ],
          ),
        ),
      ),
      GoRoute(
        path: '/profile-edit',
        builder: (context, state) => const ProfileEditScreen(),
      ),
      GoRoute(
        path: '/profile-preferences',
        builder: (context, state) => const ProfilePreferencesScreen(),
      ),
    ],
  );
}
