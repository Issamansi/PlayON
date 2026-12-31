import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playon/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Verified observations unlock a rating at five', () {
    expect(assessedRating([80, 84], 4), 0);
    expect(assessedRating([80, 84], 5), 82);
    expect(rules.length, 16);
  });
  testWidgets('Local investor journeys and responsive smoke test', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    repository = Local(await SharedPreferences.getInstance());
    final container = ProviderContainer();
    addTearDown(container.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const PlayOn()),
    );
    await tester.pumpAndSettle();
    Future<void> route(String path) async {
      router.go('/$path');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: path);
    }

    Future<void> tap(String label) async {
      final target = find.text(label);
      await tester.scrollUntilVisible(
        target,
        220,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 25,
      );
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    final store = container.read(session.notifier);
    expect(find.text('Issa Mansi'), findsOneWidget);
    await route('match-0');
    await tap('CAM');
    await tap('Join match');
    expect(repository.read()['join0.0.0'], 0);
    await route('live-0');
    await tap('Simulate QR check-in');
    await tap('Start match');
    await tap('A +1');
    await tap('Finish match');
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(repository.read()['stage0.0'], 3);
    await route('venue-0');
    await tap('Review booking');
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(repository.read()['bookings'], hasLength(1));
    store.put({'role': 4, 'me': 50});
    await route('evaluate-50');
    await tap('Submit evaluation');
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(repository.read()['rating50.0'], 75);
    store.put({'role': 5});
    await route('profile-50');
    await tap('Send trial');
    store.put({'role': 0});
    await route('trials');
    await tap('Accept');
    expect(repository.read()['status0'], 1);
    for (int i = 0; i < 12; i++) {
      tester.view.physicalSize = Size(i == 11 ? 1270 : 360, 800);
      store.put({'role': i, 'light': i.isEven, 'arabic': i.isOdd});
      await route('home');
    }
    tester.view.physicalSize = const Size(320, 684);
    store.put({'role': 0, 'light': true, 'arabic': true});
    for (final path in [
      'home',
      'explore',
      'cup',
      'profile',
      'settings',
      'talent',
      'matches',
      'match-1',
      'card-0',
      'teams',
      'venues',
      'demo',
      'welcome',
      'feed',
      'create',
      'events',
      'rank',
      'edit-0',
      'jobs',
      'chat-3',
      'inbox',
      'pro',
      'bookings',
    ]) {
      await route(path);
    }
    store.reset();
    await route('home');
    expect(repository.read(), isEmpty);
  });
}
