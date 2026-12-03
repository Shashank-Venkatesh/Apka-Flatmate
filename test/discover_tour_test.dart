import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:apka_flatmate/features/discover/discover_screen.dart';
import 'package:apka_flatmate/features/discover/discover_tour.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppTourStatus.resetForTesting();
  });

  testWidgets('walks through four steps and persists completion', (
    tester,
  ) async {
    await _pumpDiscover(tester);

    expect(find.text('1 of 4'), findsOneWidget);
    expect(
      find.text(
        'Looking for a flatmate in a particular area? Your location helps you discover people around your preferred place.',
      ),
      findsOneWidget,
    );
    final firstPopup = tester.getRect(
      find.byKey(const ValueKey('discover-tour-popup')),
    );
    final location = tester.getRect(find.text('CHENNAI'));
    expect(
      firstPopup.top,
      greaterThan(location.bottom),
      reason: 'Popup rect: $firstPopup; location rect: $location',
    );
    expect(find.byKey(const ValueKey('discover-tour-back')), findsNothing);

    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 4'), findsOneWidget);
    expect(
      find.text(
        "Not everyone's lifestyle is the same. Use filters to find people who match your preferences, habits, and living style.",
      ),
      findsOneWidget,
    );
    expect(
      tester.getRect(find.byKey(const ValueKey('discover-tour-popup'))).top,
      greaterThan(tester.getRect(find.byTooltip('Open filters')).bottom),
    );

    await tester.tap(find.byKey(const ValueKey('discover-tour-back')));
    await tester.pumpAndSettle();
    expect(find.text('1 of 4'), findsOneWidget);

    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();
    expect(find.text('3 of 4'), findsOneWidget);
    expect(find.text('ABOUT THIS PROFILE'), findsOneWidget);
    final details = tester.getRect(
      find.byKey(const ValueKey('discover-tour-profile-details')),
    );
    final detailsPopup = tester.getRect(
      find.byKey(const ValueKey('discover-tour-popup')),
    );
    expect(
      detailsPopup.bottom,
      lessThanOrEqualTo(details.top),
      reason: 'Popup: $detailsPopup; highlighted details: $details',
    );
    expect(
      details.bottom,
      lessThanOrEqualTo(
        tester.view.physicalSize.height / tester.view.devicePixelRatio,
      ),
    );

    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();
    expect(find.text('4 of 4'), findsOneWidget);
    expect(find.text('PASS'), findsOneWidget);
    expect(find.text('LIKE'), findsOneWidget);
    final finalPopup = tester.getRect(
      find.byKey(const ValueKey('discover-tour-popup')),
    );
    expect(finalPopup.bottom, lessThan(tester.getRect(find.text('PASS')).top));
    expect(finalPopup.bottom, lessThan(tester.getRect(find.text('LIKE')).top));
    expect(
      tester.getRect(find.text('PASS')).bottom,
      lessThanOrEqualTo(
        tester.view.physicalSize.height / tester.view.devicePixelRatio,
      ),
    );
    expect(
      tester.getRect(find.text('LIKE')).bottom,
      lessThanOrEqualTo(
        tester.view.physicalSize.height / tester.view.devicePixelRatio,
      ),
    );

    await tester.tap(find.text("LET'S GO"));
    await tester.pumpAndSettle();
    expect(find.text('4 of 4'), findsNothing);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool(AppTourStatus.appTourCompletedKey), isTrue);
    expect(preferences.getBool(AppTourStatus.onboardingCompletedKey), isNull);
  });

  testWidgets('Skip tour persists completion and closes the pop-up', (
    tester,
  ) async {
    await _pumpDiscover(tester);

    await tester.tap(find.byKey(const ValueKey('discover-tour-skip')));
    await tester.pumpAndSettle();

    expect(find.text('1 of 4'), findsNothing);
    expect(
      (await SharedPreferences.getInstance()).getBool(
        AppTourStatus.appTourCompletedKey,
      ),
      isTrue,
    );
  });

  test('release gating persists; debug mode allows one tour per run', () async {
    SharedPreferences.setMockInitialValues({
      AppTourStatus.appTourCompletedKey: true,
    });

    expect(
      await AppTourStatus.shouldShowTour(forceForLocalTesting: false),
      isFalse,
    );

    AppTourStatus.resetForTesting();
    expect(
      await AppTourStatus.shouldShowTour(forceForLocalTesting: true),
      isTrue,
    );
    AppTourStatus.markStarted();
    expect(
      await AppTourStatus.shouldShowTour(forceForLocalTesting: true),
      isFalse,
    );
  });
}

Future<void> _pumpDiscover(WidgetTester tester) async {
  await tester.pumpWidget(
    const ProviderScope(
      child: MaterialApp(home: Scaffold(body: DiscoverScreen())),
    ),
  );
  await tester.pumpAndSettle();
}
