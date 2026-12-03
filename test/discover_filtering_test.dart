import 'dart:ui' show Size;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:apka_flatmate/data/demo/demo_profiles.dart';
import 'package:apka_flatmate/features/discover/discover_tour.dart';
import 'package:apka_flatmate/features/discover/filtering/discover_filter_state.dart';
import 'package:apka_flatmate/features/discover/filtering/discover_filters.dart';
import 'package:apka_flatmate/features/discover/filtering/filter_engine.dart';
import 'package:apka_flatmate/main.dart';

void main() {
  group('filterAndRankProfiles', () {
    test(
      'mandatory filters combine with AND and values within a field use OR',
      () {
        final filters = DiscoverFilters(
          locations: {'city:chennai', 'city:bengaluru'},
          locationPriority: FilterPriority.mustHave,
          minimumBudget: 13000,
          maximumBudget: 14000,
          budgetEnabled: true,
          budgetPriority: FilterPriority.mustHave,
          selections: {
            FilterField.smoking: FilterSelection(
              values: {'Never', 'Occasionally'},
              priority: FilterPriority.mustHave,
            ),
          },
        );

        expect(
          filterAndRankProfiles(
            demoProfiles,
            filters,
          ).map((profile) => profile.name),
          ['Meera', 'Kabir'],
        );
      },
    );

    test('unknown candidate data never satisfies a mandatory filter', () {
      final filters = DiscoverFilters(
        selections: {
          FilterField.vaping: FilterSelection(
            values: {'Occasionally'},
            priority: FilterPriority.mustHave,
          ),
        },
      );

      expect(filterAndRankProfiles(demoProfiles, filters), isEmpty);
    });

    test('soft preferences rank matches without excluding other profiles', () {
      final filters = DiscoverFilters(
        selections: {
          FilterField.smoking: FilterSelection(values: {'Never'}),
        },
      );

      expect(
        filterAndRankProfiles(
          demoProfiles,
          filters,
        ).map((profile) => profile.name),
        ['Arjun', 'Meera', 'Kabir'],
      );
    });

    test("doesn't matter selections do not restrict discovery", () {
      final filters = DiscoverFilters(
        locations: {'city:chennai'},
        locationPriority: FilterPriority.doesntMatter,
        selections: {
          FilterField.smoking: FilterSelection(
            values: {'Never'},
            priority: FilterPriority.doesntMatter,
          ),
        },
      );

      expect(filterAndRankProfiles(demoProfiles, filters), hasLength(3));
      expect(filters.activeFilterCount, 0);
    });

    test('removing one selected value preserves the other values', () {
      final filters = DiscoverFilters(
        selections: {
          FilterField.smoking: FilterSelection(
            values: {'Never', 'Occasionally'},
            priority: FilterPriority.mustHave,
          ),
        },
      );

      final updated = filters.withOption(
        FilterField.smoking,
        'Never',
        selected: false,
      );

      expect(updated.selections[FilterField.smoking]?.values, {'Occasionally'});
      expect(
        filterAndRankProfiles(
          demoProfiles,
          updated,
        ).map((profile) => profile.name),
        ['Kabir'],
      );
    });
  });

  test(
    'draft changes are applied only on confirmation and discarded on cancel',
    () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(
        discoverFilterControllerProvider.notifier,
      );
      final draft = DiscoverFilters().withOption(
        FilterField.smoking,
        'Never',
        selected: true,
      );

      controller.beginDraft();
      controller.updateDraft(draft);
      expect(
        container
            .read(discoverFilterControllerProvider)
            .applied
            .activeFilterCount,
        0,
      );

      controller.cancelDraft();
      expect(
        container
            .read(discoverFilterControllerProvider)
            .draft
            .activeFilterCount,
        0,
      );

      controller.beginDraft();
      controller.updateDraft(draft);
      controller.applyDraft();
      expect(
        container
            .read(discoverFilterControllerProvider)
            .applied
            .activeFilterCount,
        1,
      );
    },
  );

  testWidgets('reset and selective removal update Discover results', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      AppTourStatus.appTourCompletedKey: true,
    });
    AppTourStatus.resetForTesting();

    await tester.pumpWidget(const ProviderScope(child: ApkaFlatmateApp()));
    await tester.pumpAndSettle();

    await _applyIndiranagarFilter(tester);
    expect(find.text('KABIR, 24'), findsOneWidget);
    expect(find.text('NO FLATMATES FOUND!'), findsNothing);

    await tester.tap(find.byTooltip('Open filters'));
    await tester.pumpAndSettle();
    expect(find.text('1 ACTIVE'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove Indiranagar filter'));
    await tester.pumpAndSettle();
    expect(find.text('0 ACTIVE'), findsOneWidget);
    await tester.tap(find.byTooltip('Close filters'));
    await tester.pumpAndSettle();
    expect(find.text('ARJUN, 23'), findsOneWidget);

    await _applyIndiranagarFilter(tester);
    await tester.tap(find.byTooltip('Open filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ADVANCED FILTERS →'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RESET ALL'));
    await tester.pumpAndSettle();
    expect(find.text('0 ACTIVE FILTERS'), findsOneWidget);
    expect(find.text('Chennai · CITY'), findsOneWidget);
    await tester.tap(find.byTooltip('Back to people'));
    await tester.pumpAndSettle();
    expect(find.text('ARJUN, 23'), findsOneWidget);

    await _applyIndiranagarFilter(tester);
    await tester.tap(find.byTooltip('Open filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RESET ALL'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close filters'));
    await tester.pumpAndSettle();
    expect(find.text('ARJUN, 23'), findsOneWidget);
    expect(find.byTooltip('Open filters'), findsOneWidget);
    expect(find.text('NO FLATMATES FOUND!'), findsNothing);
  });
}

Future<void> _applyIndiranagarFilter(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Open filters'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('ADVANCED FILTERS →'));
  await tester.pumpAndSettle();

  final locality = find.text('Indiranagar · LOCALITY');
  await tester.ensureVisible(locality);
  await tester.pumpAndSettle();
  await tester.tap(locality);
  await tester.pumpAndSettle();
  final mustHave = find.text('MUST HAVE').first;
  await tester.ensureVisible(mustHave);
  await tester.pumpAndSettle();
  await tester.tap(mustHave);
  await tester.tap(find.text('APPLY FILTERS · 1'));
  await tester.pumpAndSettle();
}
