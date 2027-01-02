import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playon/main.dart';
import 'package:playon/data/training.dart';

class Memory implements Repository {
  @override
  Data read() => {};
  @override
  Future<void> save(Data v) async {}
}

class TestDiary implements Diary {
  final controller = StreamController<List<Training>>.broadcast();
  Training? current;
  @override
  Stream<List<Training>> watch() => controller.stream;
  @override
  Future<void> save(Training item) async {
    current = Training(
      id: item.id ?? '1',
      title: item.title,
      sport: item.sport,
      date: item.date,
      minutes: item.minutes,
      notes: item.notes,
      done: item.done,
    );
    controller.add([current!]);
  }

  @override
  Future<void> remove(String id) async {
    expect(id, '1');
    current = null;
    controller.add([]);
  }
}

void main() {
  setUp(() {
    repository = Memory();
  });
  Widget app(Widget child) => ProviderScope(child: MaterialApp(home: child));
  testWidgets('Sign up rejects invalid email, short or mismatching passwords', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(SignIn(mode: AuthMode.register, onDemo: () {})),
    );
    await tester.enterText(find.byKey(const Key('email')), 'wrong');
    await tester.enterText(find.byKey(const Key('password')), '123');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Use at least 8 characters'), findsOneWidget);
    expect(find.text('Passwords do not match'), findsOneWidget);
  });
  testWidgets(
    'Diary receives stream, validates input and handles add, edit, search and delete',
    (tester) async {
      final diary = TestDiary();
      addTearDown(diary.controller.close);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 940);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        app(
          DiaryHome(
            diary: diary,
            email: 'test@example.org',
            onDemo: () {},
            onLogout: () async {},
          ),
        ),
      );
      diary.controller.add([]);
      await tester.pumpAndSettle();
      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      await tap(find.text('Add session'));
      await tester.enterText(find.byKey(const Key('minutes')), '0');
      await tap(find.text('Save session'));
      expect(find.text('Enter 1 to 600 minutes'), findsOneWidget);
      expect(diary.current, isNull);
      await tester.enterText(find.byKey(const Key('title')), 'Speed drills');
      await tester.enterText(find.byKey(const Key('minutes')), '40');
      await tap(find.text('Save session'));
      expect(find.text('Speed drills'), findsOneWidget);
      await tap(find.text('Edit'));
      await tester.enterText(find.byKey(const Key('minutes')), '55');
      await tap(find.text('Completed'));
      await tap(find.text('Save session'));
      expect(diary.current!.minutes, 55);
      expect(diary.current!.done, isTrue);
      await tester.enterText(find.byKey(const Key('search')), 'absent');
      await tester.pumpAndSettle();
      expect(find.text('Speed drills'), findsNothing);
      await tester.enterText(find.byKey(const Key('search')), '');
      await tester.pumpAndSettle();
      await tap(find.byTooltip('Delete session'));
      await tap(find.text('Cancel'));
      expect(diary.current, isNotNull);
      await tap(find.byTooltip('Delete session'));
      await tap(find.text('Delete'));
      expect(diary.current, isNull);
      expect(find.text('Speed drills'), findsNothing);
    },
  );
}
