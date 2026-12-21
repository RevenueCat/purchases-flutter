import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const mainChannel = MethodChannel('purchases_ui_flutter');
  const callbacks = MethodChannel('com.revenuecat.purchasesui/Checkpoints');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final starts = <MethodCall>[];
  final commands = <MethodCall>[];
  final removers = <void Function()>[];
  final replies = <Completer<Object?>>[];
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  String start({
    PaywallPresenter? presenter,
    CheckpointErrorDialogFactory? factory,
  }) {
    removers.add(RevenueCatUI.checkpoint('upgrade', (_) {},
        params: CheckpointParams(
          paywallPresenter: presenter,
          errorDialogFactory: factory,
        )));
    return starts.last.arguments['callId'] as String;
  }

  Future<void> event(String method, String callId,
      {String requestId = 'request', Object? params, Object? error}) async {
    final done = Completer<void>();
    messenger.handlePlatformMessage(
        callbacks.name,
        callbacks.codec.encodeMethodCall(
          MethodCall(method, {
            'callId': callId,
            'requestId': requestId,
            if (params != null) 'params': params,
            if (error != null) 'error': error
          }),
        ),
        (_) => done.complete());
    await done.future;
    await settle();
  }

  final paywallParams = {
    'checkpointIdentifier': 'upgrade',
    'customVariables': {'name': 'Taylor', 'level': 12, 'premium': true},
    'presentationMode': 'MODAL_SHEET',
    'offering': {
      'identifier': 'pro',
      'serverDescription': 'Pro',
      'metadata': <String, Object>{},
      'availablePackages': <Object>[]
    },
  };
  const error = {
    'kind': 'flowResultSyncFailed',
    'code': 10,
    'message': 'Offline'
  };

  setUp(() {
    messenger.setMockMethodCallHandler(mainChannel, (call) {
      starts.add(call);
      final reply = Completer<Object?>();
      replies.add(reply);
      return reply.future;
    });
    messenger.setMockMethodCallHandler(callbacks, (call) async {
      if (call.method != 'initialize') commands.add(call);
      return null;
    });
  });
  tearDown(() async {
    for (final remove in removers) {
      remove();
    }
    RevenueCatUI.setPaywallPresenter(null);
    RevenueCatUI.setErrorDialogFactory(null);
    await settle();
    messenger.setMockMethodCallHandler(mainChannel, null);
    messenger.setMockMethodCallHandler(callbacks, null);
    starts.clear();
    commands.clear();
    removers.clear();
    replies.clear();
  });

  test('routes typed paywall params and completes at most once', () async {
    PaywallPresentationParams? received;
    final id = start(presenter: (params, complete) {
      received = params;
      complete(PaywallPresentationResult.continued);
      complete(PaywallPresentationResult.navigatedBack);
    });
    expect(starts.single.arguments['useCustomPaywallPresenter'], true);
    await event('onPaywallPresentation', id, params: paywallParams);
    expect(received!.checkpointIdentifier, 'upgrade');
    expect(received!.offering.identifier, 'pro');
    expect(received!.presentationMode, FlowPresentationMode.modalSheet);
    expect(received!.customVariables, {
      'name': const CustomVariableValue.string('Taylor'),
      'level': const CustomVariableValue.number(12),
      'premium': const CustomVariableValue.boolean(true)
    });
    expect(
        commands
            .where((c) => c.method == 'completePaywallPresentation')
            .single
            .arguments,
        {'requestId': 'request', 'result': 'CONTINUED'});
  });

  test('captures the global presenter and falls back to native UI when cleared',
      () async {
    final called = <String>[];
    RevenueCatUI.setPaywallPresenter((_, complete) {
      called.add('first');
      complete(PaywallPresentationResult.closed);
    });
    final first = start();
    RevenueCatUI.setPaywallPresenter((_, complete) {
      called.add('second');
      complete(PaywallPresentationResult.closed);
    });
    final second = start(presenter: (_, complete) {
      called.add('override');
      complete(PaywallPresentationResult.closed);
    });
    RevenueCatUI.setPaywallPresenter(null);
    start();
    expect(starts.last.arguments['useCustomPaywallPresenter'], false);
    await event('onPaywallPresentation', first, params: paywallParams);
    await event('onPaywallPresentation', second,
        requestId: 'second', params: paywallParams);
    expect(called, ['first', 'override']);
    expect(commands.every((c) => c.arguments['result'] == 'CLOSED'), true);
  });

  for (final asynchronous in [false, true]) {
    test('backs out when ${asynchronous ? 'async' : 'sync'} presenter throws',
        () async {
      final id = start(
          presenter: asynchronous
              ? (_, __) async {
                  throw StateError('boom');
                }
              : (_, __) {
                  throw StateError('boom');
                });
      await event('onPaywallPresentation', id, params: paywallParams);
      expect(commands.first.arguments,
          {'requestId': 'request', 'result': 'NAVIGATED_BACK'});
    });
  }

  test('keeps explicit completion when the presenter subsequently fails',
      () async {
    final id = start(presenter: (_, complete) async {
      complete(PaywallPresentationResult.continued);
      throw StateError('navigation failed after completion');
    });
    await event('onPaywallPresentation', id, params: paywallParams);
    expect(commands.single.method, 'completePaywallPresentation');
    expect(commands.single.arguments, {
      'requestId': 'request',
      'result': 'CONTINUED',
    });
  });

  test('a returned future does not complete the paywall', () async {
    final id = start(presenter: (_, __) async {});
    await event('onPaywallPresentation', id, params: paywallParams);
    expect(commands, isEmpty);
  });

  test('malformed paywall params back out without invoking presenter',
      () async {
    var called = false;
    final id = start(presenter: (_, __) {
      called = true;
    });
    await event('onPaywallPresentation', id, params: {'bad': true});
    expect(called, false);
    expect(commands.first.arguments['result'], 'NAVIGATED_BACK');
  });

  test('removal cancels queued presentations and defaults late errors',
      () async {
    var called = false;
    final id = start(
        presenter: (_, __) {
          called = true;
        },
        factory: (_) => const CheckpointErrorDialogOutcome.suppress());
    removers.single();
    removers.single();
    await event('onPaywallPresentation', id, params: paywallParams);
    await event('onErrorDialogRequested', id, error: error);
    expect(called, false);
    expect(
        commands.where((c) => c.method == 'detachCheckpoint').single.arguments,
        {'callId': id, 'activePaywallRequestId': null});
    expect(
        commands
            .where((c) => c.method == 'completePaywallPresentation')
            .single
            .arguments['result'],
        'NAVIGATED_BACK');
    expect(
        commands
            .where((c) => c.method == 'resolveErrorDialog')
            .single
            .arguments['outcome'],
        {'type': 'useDefault'});
  });

  test('already presented paywall can complete after callback removal',
      () async {
    late void Function(PaywallPresentationResult) complete;
    final id = start(presenter: (_, callback) {
      complete = callback;
    });
    await event('onPaywallPresentation', id, params: paywallParams);
    removers.single();
    expect(commands.last.arguments,
        {'callId': id, 'activePaywallRequestId': 'request'});
    complete(PaywallPresentationResult.continued);
    await settle();
    expect(commands.last.arguments,
        {'requestId': 'request', 'result': 'CONTINUED'});
  });

  test('uses the custom error factory after the paywall closes', () async {
    final id = start(
      presenter: (_, complete) => complete(PaywallPresentationResult.closed),
      factory: (_) => const CheckpointErrorDialogOutcome.suppress(),
    );
    await event('onPaywallPresentation', id, params: paywallParams);
    expect(commands.single.method, 'completePaywallPresentation');
    expect(commands.single.arguments['result'], 'CLOSED');

    await event('onErrorDialogRequested', id, requestId: 'sync', error: error);
    expect(commands.last.method, 'resolveErrorDialog');
    expect(commands.last.arguments, {
      'requestId': 'sync',
      'outcome': {'type': 'suppress'},
    });
  });

  test(
    'captures the registered error factory at each checkpoint invocation',
    () async {
      final called = <String>[];
      RevenueCatUI.setErrorDialogFactory((_) {
        called.add('first');
        return const CheckpointErrorDialogOutcome.suppress();
      });
      removers.add(RevenueCatUI.checkpoint('upgrade', (_) {}));
      final first = starts.last.arguments['callId'] as String;

      RevenueCatUI.setErrorDialogFactory((_) async {
        called.add('second');
        return const CheckpointErrorDialogOutcome.useDefault();
      });
      final second = start(factory: null);
      RevenueCatUI.setErrorDialogFactory(null);
      start();
      expect(starts.map((call) => call.arguments['hasErrorDialogFactory']), [
        true,
        true,
        false,
      ]);

      await event(
        'onErrorDialogRequested',
        second,
        requestId: 'second',
        error: error,
      );
      await event(
        'onErrorDialogRequested',
        first,
        requestId: 'first',
        error: error,
      );
      expect(called, ['second', 'first']);
      expect(commands.map((call) => call.arguments), [
        {
          'requestId': 'second',
          'outcome': {'type': 'useDefault'},
        },
        {
          'requestId': 'first',
          'outcome': {'type': 'suppress'},
        },
      ]);
    },
  );

  test(
    'per-call overrides and failures leave the registered factory intact',
    () async {
      var globalCalls = 0;
      RevenueCatUI.setErrorDialogFactory((_) {
        globalCalls++;
        return const CheckpointErrorDialogOutcome.suppress();
      });
      final override = start(
        factory: (_) => const CheckpointErrorDialogOutcome.useDefault(),
      );
      final failedOverride = start(factory: (_) => throw StateError('boom'));
      final inherited = start();
      expect(starts.map((call) => call.arguments['hasErrorDialogFactory']), [
        true,
        true,
        true,
      ]);

      await event('onErrorDialogRequested', override, error: error);
      await event('onErrorDialogRequested', failedOverride, error: error);
      expect(globalCalls, 0);
      expect(commands.map((call) => call.arguments['outcome']), [
        {'type': 'useDefault'},
        {'type': 'useDefault'},
      ]);
      await event('onErrorDialogRequested', inherited, error: error);
      expect(globalCalls, 1);
      expect(commands.last.arguments['outcome'], {'type': 'suppress'});
    },
  );

  test('uses typed async error factory and maps primary button title',
      () async {
    CheckpointError? received;
    final id = start(factory: (error) async {
      received = error;
      return const CheckpointErrorDialogOutcome.show(CheckpointErrorDialog(
          message: 'Try again', primaryButtonTitle: 'OK'));
    });
    expect(starts.single.arguments['hasErrorDialogFactory'], true);
    await event('onErrorDialogRequested', id, error: error);
    expect(received!.kind, CheckpointErrorKind.flowResultSyncFailed);
    expect(received!.code, 10);
    expect(received!.message, 'Offline');
    expect(commands.single.arguments, {
      'requestId': 'request',
      'outcome': {
        'type': 'show',
        'dialog': {'message': 'Try again', 'buttonTitle': 'OK'}
      }
    });
  });

  for (final entry in {
    'useDefault': const CheckpointErrorDialogOutcome.useDefault(),
    'suppress': const CheckpointErrorDialogOutcome.suppress(),
  }.entries) {
    test('resolves ${entry.key} factory outcome', () async {
      final id = start(factory: (_) => entry.value);
      await event('onErrorDialogRequested', id, error: error);
      expect(commands.single.arguments['outcome'], {'type': entry.key});
    });
  }

  for (final invalid in [false, true]) {
    test(
        'falls back to default when factory ${invalid ? 'returns empty content' : 'throws'}',
        () async {
      final id = start(factory: (_) async {
        if (!invalid) throw StateError('boom');
        return const CheckpointErrorDialogOutcome.show(
            CheckpointErrorDialog(message: '', primaryButtonTitle: 'OK'));
      });
      await event('onErrorDialogRequested', id, error: error);
      expect(commands.single.arguments['outcome'], {'type': 'useDefault'});
    });
  }

  test('removal while factory is pending prevents a late resolution', () async {
    final response = Completer<CheckpointErrorDialogOutcome>();
    final invoked = Completer<void>();
    RevenueCatUI.setErrorDialogFactory((_) {
      if (!invoked.isCompleted) invoked.complete();
      return response.future;
    });
    final id = start();
    final pendingEvent = event('onErrorDialogRequested', id, error: error);
    await invoked.future;
    removers.single();
    response.complete(const CheckpointErrorDialogOutcome.suppress());
    await pendingEvent;
    expect(commands.map((c) => c.method), ['detachCheckpoint']);

    await event('onErrorDialogRequested', id, requestId: 'late', error: error);
    expect(commands.last.arguments, {
      'requestId': 'late',
      'outcome': {'type': 'useDefault'},
    });
  });

  test('matches out-of-order error replies to requests in the same checkpoint',
      () async {
    final first = Completer<CheckpointErrorDialogOutcome>();
    final second = Completer<CheckpointErrorDialogOutcome>();
    final id = start(
        factory: (error) => error.code == 1 ? first.future : second.future);
    final firstEvent = event('onErrorDialogRequested', id,
        requestId: 'one', error: {...error, 'code': 1});
    final secondEvent = event('onErrorDialogRequested', id,
        requestId: 'two', error: {...error, 'code': 2});

    second.complete(const CheckpointErrorDialogOutcome.suppress());
    await secondEvent;
    expect(commands.single.method, 'resolveErrorDialog');
    expect(commands.single.arguments, {
      'requestId': 'two',
      'outcome': {'type': 'suppress'},
    });

    first.complete(const CheckpointErrorDialogOutcome.useDefault());
    await firstEvent;
    expect(commands, hasLength(2));
    expect(commands.last.method, 'resolveErrorDialog');
    expect(commands.last.arguments, {
      'requestId': 'one',
      'outcome': {'type': 'useDefault'},
    });
  });

  test('concurrent calls keep their error factories separate', () async {
    final first =
        start(factory: (_) => const CheckpointErrorDialogOutcome.suppress());
    final second =
        start(factory: (_) => const CheckpointErrorDialogOutcome.useDefault());
    expect(first, isNot(second));
    await event('onErrorDialogRequested', second,
        requestId: 'two', error: error);
    await event('onErrorDialogRequested', first,
        requestId: 'one', error: error);
    expect(commands.map((c) => c.arguments), [
      {
        'requestId': 'two',
        'outcome': {'type': 'useDefault'}
      },
      {
        'requestId': 'one',
        'outcome': {'type': 'suppress'}
      },
    ]);
  });

  test('native startup error releases callbacks and defaults late requests',
      () async {
    final id =
        start(factory: (_) => const CheckpointErrorDialogOutcome.suppress());
    replies.single.completeError(PlatformException(code: 'NOT_CONFIGURED'));
    await settle();
    await event('onErrorDialogRequested', id, error: error);
    expect(commands.last.arguments['outcome'], {'type': 'useDefault'});
  });
}
