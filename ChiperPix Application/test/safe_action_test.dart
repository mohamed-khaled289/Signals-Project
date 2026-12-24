import 'dart:async';

import 'package:chiperpix/helpers/safe_action.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('العملية الناجحة بتكمل من غير onError', () async {
    var completed = false;
    Object? caught;

    runGuarded(
      () async {
        await Future<void>.delayed(Duration.zero);
        completed = true;
      },
      onError: (error, stack) => caught = error,
    );

    await Future<void>.delayed(Duration.zero);
    expect(completed, isTrue);
    expect(caught, isNull);
  });

  test('خطأ async بيوصل onError بالـ stack بدل ما يضيع', () async {
    final done = Completer<void>();
    Object? caught;
    StackTrace? caughtStack;

    runGuarded(
      () async {
        await Future<void>.delayed(Duration.zero);
        throw StateError('boom');
      },
      onError: (error, stack) {
        caught = error;
        caughtStack = stack;
        done.complete();
      },
    );

    await done.future;
    expect(caught, isA<StateError>());
    expect(caughtStack, isNotNull);
  });

  test('خطأ فوري قبل أي await بيوصل onError برضه', () async {
    final done = Completer<void>();
    Object? caught;

    runGuarded(
      () => throw StateError('sync boom'),
      onError: (error, stack) {
        caught = error;
        done.complete();
      },
    );

    await done.future;
    expect(caught, isA<StateError>());
  });
}
