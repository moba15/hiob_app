import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';
import 'package:smart_home/model/device/device_interface.dart';
import 'package:smart_home/services/device/device_service_interface.dart';

class _ControlCall {
  final String deviceId;
  final dynamic value;

  const _ControlCall(this.deviceId, this.value);
}

class _FakeDeviceService implements DeviceServiceInterface<DeviceInterface> {
  final StreamController<Map<String, dynamic>> batchController =
      StreamController<Map<String, dynamic>>.broadcast();

  Map<String, dynamic> backingValues;
  final List<_ControlCall> controlCalls = [];
  Future<bool> Function(String deviceId, dynamic value)? onControl;

  _FakeDeviceService({Map<String, dynamic>? initialValues})
    : backingValues = Map<String, dynamic>.from(initialValues ?? {});

  @override
  Stream<Map<String, dynamic>> get objectBatchValueStream =>
      batchController.stream;

  @override
  Map<String, dynamic> get currentValuesMap => backingValues;

  @override
  Future<bool> controllDevice<T>({
    required String deviceId,
    required T value,
  }) async {
    controlCalls.add(_ControlCall(deviceId, value));
    if (onControl != null) {
      return onControl!(deviceId, value);
    }
    return true;
  }

  Future<void> dispose() => batchController.close();

  @override
  Future<void> fetchAndUpdateDevices() async {}

  @override
  Future<List<DeviceInterface>> getAllDevices({required int limit}) async => [];

  @override
  Future<DeviceInterface?> getDeviceById({required String id}) async => null;

  @override
  T? getDeviceValue<T>({required DeviceInterface device}) =>
      backingValues[device.id] as T?;

  @override
  Future<List<String>> getSelectableFilters() async => [];

  @override
  void listenToDeviceChanges() {}

  @override
  List<String> get preDefinedFilters => const [];

  @override
  Future<List<DeviceInterface>> searchDevices({
    required String userQuery,
    Map<String, bool> filters = const {},
  }) async => [];

  @override
  void updateFilters(List<String> filters) {}
}

void main() {
  group('DeviceState (Blackbox - PLAN Phase 2.2 & §3.1)', () {
    // What: Verifies DeviceState.getValue returns null for null/missing keys
    //       and the stored value for present keys.
    // Why:  All migrated widgets query DeviceState via BlocSelector using
    //       state.getValue(dataPointId) (PLAN §3.1/§3.2), where unassigned or
    //       not-yet-synced datapoints must resolve safely without throwing.
    test('DSB-03: getValue handles null, missing, and present keys', () {
      const state = DeviceState(
        values: {'light.1': true, 'temp.1': 21.5, 'nullable': null},
      );

      expect(state.getValue(null), isNull);
      expect(state.getValue('does.not.exist'), isNull);
      expect(state.getValue('light.1'), isTrue);
      expect(state.getValue('temp.1'), 21.5);
      expect(state.getValue('nullable'), isNull);
    });

    // What: Verifies DeviceState equality compares only updateSequence (O(1))
    //       and copyWith increments updateSequence by 1.
    // Why:  PLAN Phase 2.2 replaces O(M) deep map equality with O(1) sequence
    //       checks so BlocSelector always re-evaluates its O(1) key lookup on
    //       each emission without scanning the entire device state map.
    test(
      'DSB-04: O(1) sequence-only equality and copyWith increments sequence',
      () {
        const s1 = DeviceState(values: {'a': 1}, updateSequence: 5);
        const s2 = DeviceState(values: {'b': 999}, updateSequence: 5);
        const s3 = DeviceState(values: {'a': 1}, updateSequence: 6);

        expect(s1, equals(s2));
        expect(s1, isNot(equals(s3)));

        final next = s1.copyWith(values: {'a': 2});
        expect(next.updateSequence, equals(6));
        expect(next.getValue('a'), equals(2));
        expect(next, isNot(equals(s1)));
      },
    );
  });

  group('DeviceStateBloc (Blackbox - PLAN Phase 2.1, 2.2, 2.4 & §3.1)', () {
    late _FakeDeviceService service;

    setUp(() {
      service = _FakeDeviceService(initialValues: {'a': 1, 'b': 'on'});
    });

    tearDown(() async {
      await service.dispose();
    });

    // What: Verifies DeviceStateBloc seeds its initial state from
    //       deviceService.currentValuesMap via a defensive copy.
    // Why:  PLAN Phase 2.2 requires initial cache seeding so widgets display
    //       known values immediately, while copying prevents external map
    //       mutations from silently corrupting BLoC state.
    test(
      'DSB-01: seeds initial state defensively from service.currentValuesMap',
      () async {
        final bloc = DeviceStateBloc(deviceService: service);
        addTearDown(bloc.close);

        expect(bloc.state.updateSequence, 0);
        expect(bloc.state.values, {'a': 1, 'b': 'on'});

        service.backingValues['a'] = 999;
        service.backingValues['injected'] = true;
        expect(bloc.state.getValue('a'), 1);
        expect(bloc.state.getValue('injected'), isNull);
      },
    );

    // What: Verifies explicit initialValues overrides deviceService.currentValuesMap.
    // Why:  PLAN §3.1/2.2 provides initialValues for deterministic seeding
    //       (such as preview/simulator scopes and isolated tests).
    test(
      'DSB-02: explicit initialValues overrides service.currentValuesMap',
      () async {
        final bloc = DeviceStateBloc(
          deviceService: service,
          initialValues: const {'x': 42},
        );
        addTearDown(bloc.close);

        expect(bloc.state.values, {'x': 42});
        expect(bloc.state.getValue('a'), isNull);
      },
    );

    // What: Verifies a 100-entry map pushed to objectBatchValueStream produces
    //       exactly 1 DeviceState emission containing all 100 values.
    // Why:  PLAN Phase 2 acceptance criteria (§9) specifically requires a
    //       100-state gRPC sync to emit 1 batched state update instead of 100
    //       individual stream events.
    blocTest<DeviceStateBloc, DeviceState>(
      'DSB-05: 100-state batch emits exactly 1 state containing all 100 values',
      build: () => DeviceStateBloc(deviceService: service),
      act: (_) {
        final batch = {for (var i = 0; i < 100; i++) 'dp.$i': i};
        service.batchController.add(batch);
      },
      expect: () => [
        isA<DeviceState>()
            .having((s) => s.updateSequence, 'updateSequence', 1)
            .having((s) => s.getValue('dp.0'), 'dp.0', 0)
            .having((s) => s.getValue('dp.99'), 'dp.99', 99)
            .having(
              (s) => s.values.length,
              'total keys (2 initial + 100)',
              102,
            ),
      ],
    );

    // What: Verifies DeviceValuesBatchUpdated merges new/updated keys into
    //       existing state without deleting untouched keys.
    // Why:  Incremental gRPC deltas only include changed datapoints; dropping
    //       unchanged keys would blank out every other widget on screen.
    blocTest<DeviceStateBloc, DeviceState>(
      'DSB-06: batch update merges into existing values without clobbering unrelated keys',
      build: () => DeviceStateBloc(
        deviceService: service,
        initialValues: const {'k1': 1, 'k2': 2},
      ),
      act: (bloc) =>
          bloc.add(const DeviceValuesBatchUpdated({'k2': 20, 'k3': 30})),
      expect: () => [
        isA<DeviceState>()
            .having((s) => s.values, 'values', {'k1': 1, 'k2': 20, 'k3': 30})
            .having((s) => s.updateSequence, 'updateSequence', 1),
      ],
    );

    // What: Verifies an empty DeviceValuesBatchUpdated({}) emits no state.
    // Why:  Guards against spurious updateSequence increments and unnecessary
    //       BlocSelector evaluations when the backend emits empty update frames.
    blocTest<DeviceStateBloc, DeviceState>(
      'DSB-07: empty batch update is a no-op',
      build: () => DeviceStateBloc(deviceService: service),
      act: (bloc) => bloc.add(const DeviceValuesBatchUpdated({})),
      expect: () => <DeviceState>[],
      verify: (bloc) => expect(bloc.state.updateSequence, 0),
    );

    // What: Verifies DeviceControlRequested emits the optimistic value
    //       immediately BEFORE controllDevice resolves, and keeps it on success.
    // Why:  PLAN Phase 2.2/2.4 specifies optimistic UI control so toggles and
    //       sliders respond instantaneously without waiting for network RTT.
    test(
      'DSB-09: optimistic control emits immediately before RPC resolves and keeps state on success',
      () async {
        final rpcCompleter = Completer<bool>();
        service.onControl = (_, _) => rpcCompleter.future;

        final bloc = DeviceStateBloc(
          deviceService: service,
          initialValues: const {'light.1': false},
        );
        addTearDown(bloc.close);

        final emitted = <DeviceState>[];
        final sub = bloc.stream.listen(emitted.add);
        addTearDown(sub.cancel);

        bloc.add(
          const DeviceControlRequested(deviceId: 'light.1', value: true),
        );
        await Future<void>.delayed(Duration.zero);

        // Optimistic state must already be emitted while RPC is still pending
        expect(emitted, hasLength(1));
        expect(bloc.state.getValue('light.1'), isTrue);
        expect(service.controlCalls, hasLength(1));
        expect(service.controlCalls.single.deviceId, 'light.1');
        expect(service.controlCalls.single.value, isTrue);

        // Completing with true must not emit any rollback state
        rpcCompleter.complete(true);
        await Future<void>.delayed(Duration.zero);

        expect(emitted, hasLength(1));
        expect(bloc.state.getValue('light.1'), isTrue);
      },
    );

    // What: Verifies string inputs with comma or dot decimals (including
    //       negative values) are normalized to double for both state and RPC.
    // Why:  PLAN Phase 2.2 requires comma-decimal number normalization (e.g.,
    //       German locale keyboards entering "21,5" or "-12,5" from README 0.0.706).
    blocTest<DeviceStateBloc, DeviceState>(
      'DSB-10: normalizes comma-decimal and numeric strings to double',
      build: () =>
          DeviceStateBloc(deviceService: service, initialValues: const {}),
      act: (bloc) {
        bloc
          ..add(const DeviceControlRequested(deviceId: 'd1', value: '21,5'))
          ..add(const DeviceControlRequested(deviceId: 'd2', value: '21.5'))
          ..add(const DeviceControlRequested(deviceId: 'd3', value: '-12,5'))
          ..add(const DeviceControlRequested(deviceId: 'd4', value: '42'));
      },
      verify: (bloc) {
        expect(bloc.state.getValue('d1'), 21.5);
        expect(bloc.state.getValue('d2'), 21.5);
        expect(bloc.state.getValue('d3'), -12.5);
        expect(bloc.state.getValue('d4'), 42.0);

        final sentById = {
          for (final call in service.controlCalls) call.deviceId: call.value,
        };
        expect(sentById, {'d1': 21.5, 'd2': 21.5, 'd3': -12.5, 'd4': 42.0});
      },
    );

    // What: Verifies non-numeric strings (text, hex colors, multi-comma strings)
    //       and non-string primitives (bool, int, null) pass through unmodified.
    // Why:  Ensures comma-decimal normalization in Phase 2.2 does not corrupt
    //       color hex codes, boolean toggles, text inputs, or null commands.
    blocTest<DeviceStateBloc, DeviceState>(
      'DSB-11: preserves non-numeric strings and non-string primitives unmodified',
      build: () =>
          DeviceStateBloc(deviceService: service, initialValues: const {}),
      act: (bloc) {
        bloc
          ..add(const DeviceControlRequested(deviceId: 's1', value: 'hello'))
          ..add(const DeviceControlRequested(deviceId: 's2', value: 'true'))
          ..add(const DeviceControlRequested(deviceId: 's3', value: '#FF00AA'))
          ..add(const DeviceControlRequested(deviceId: 's4', value: '1,2,3'))
          ..add(const DeviceControlRequested(deviceId: 'b1', value: true))
          ..add(const DeviceControlRequested(deviceId: 'i1', value: 10))
          ..add(
            const DeviceControlRequested<dynamic>(deviceId: 'n1', value: null),
          );
      },
      verify: (bloc) {
        expect(bloc.state.getValue('s1'), 'hello');
        expect(bloc.state.getValue('s2'), 'true');
        expect(bloc.state.getValue('s3'), '#FF00AA');
        expect(bloc.state.getValue('s4'), '1,2,3');
        expect(bloc.state.getValue('b1'), isTrue);
        expect(bloc.state.getValue('i1'), 10);
        expect(bloc.state.getValue('n1'), isNull);

        final sentById = {
          for (final call in service.controlCalls) call.deviceId: call.value,
        };
        expect(sentById, {
          's1': 'hello',
          's2': 'true',
          's3': '#FF00AA',
          's4': '1,2,3',
          'b1': true,
          'i1': 10,
          'n1': null,
        });
      },
    );

    // What: Verifies optimistic value is rolled back to previousValue when
    //       controllDevice returns false.
    // Why:  PLAN Phase 2.2/2.4 and §9 require failed control RPCs to revert the
    //       optimistic UI state so widgets never display stale false-positive state.
    blocTest<DeviceStateBloc, DeviceState>(
      'DSB-12: rolls back optimistic value when controllDevice returns false',
      build: () {
        service.onControl = (_, _) async => false;
        return DeviceStateBloc(
          deviceService: service,
          initialValues: const {'light.1': false},
        );
      },
      act: (bloc) => bloc.add(
        const DeviceControlRequested(deviceId: 'light.1', value: true),
      ),
      expect: () => [
        isA<DeviceState>()
            .having((s) => s.getValue('light.1'), 'optimistic', true)
            .having((s) => s.updateSequence, 'seq', 1),
        isA<DeviceState>()
            .having((s) => s.getValue('light.1'), 'rolled back', false)
            .having((s) => s.updateSequence, 'seq', 2),
      ],
    );

    // What: Verifies exceptions thrown by controllDevice are caught safely and
    //       trigger rollback to previousValue.
    // Why:  Network drops or gRPC errors during control must not crash the BLoC
    //       or leave optimistic state stuck.
    blocTest<DeviceStateBloc, DeviceState>(
      'DSB-13: rolls back optimistic value when controllDevice throws',
      build: () {
        service.onControl = (_, _) async => throw Exception('RPC timeout');
        return DeviceStateBloc(
          deviceService: service,
          initialValues: const {'dimmer': 50},
        );
      },
      act: (bloc) =>
          bloc.add(const DeviceControlRequested(deviceId: 'dimmer', value: 80)),
      expect: () => [
        isA<DeviceState>().having(
          (s) => s.getValue('dimmer'),
          'optimistic',
          80,
        ),
        isA<DeviceState>().having(
          (s) => s.getValue('dimmer'),
          'rolled back',
          50,
        ),
      ],
    );

    // What: Verifies rollback restores null when the controlled datapoint had
    //       no prior entry in state.values.
    // Why:  Edge case for first-time writes to an uncached datapoint that fail
    //       on the backend.
    blocTest<DeviceStateBloc, DeviceState>(
      'DSB-14: rolls back to null when key did not previously exist',
      build: () {
        service.onControl = (_, _) async => false;
        return DeviceStateBloc(deviceService: service, initialValues: const {});
      },
      act: (bloc) =>
          bloc.add(const DeviceControlRequested(deviceId: 'new.dp', value: 1)),
      expect: () => [
        isA<DeviceState>().having((s) => s.getValue('new.dp'), 'optimistic', 1),
        isA<DeviceState>().having(
          (s) => s.getValue('new.dp'),
          'rolled back',
          isNull,
        ),
      ],
    );

    // What: Verifies rolling back a failed command on key 'a' preserves a
    //       concurrent batch update to key 'b' that arrived while 'a' was in flight.
    // Why:  Restoring an old snapshot of the entire map instead of rolling back
    //       only the failed key would silently discard live updates for other devices.
    test(
      'DSB-15: rollback preserves concurrent batch updates to other keys',
      () async {
        final completer = Completer<bool>();
        service.onControl = (_, _) => completer.future;

        final bloc = DeviceStateBloc(
          deviceService: service,
          initialValues: const {'a': 1, 'b': 2},
        );
        addTearDown(bloc.close);

        bloc.add(const DeviceControlRequested(deviceId: 'a', value: 100));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.getValue('a'), 100);

        service.batchController.add(const {'b': 99});
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.getValue('b'), 99);

        completer.complete(false);
        await Future<void>.delayed(Duration.zero);

        expect(bloc.state.getValue('a'), 1);
        expect(bloc.state.getValue('b'), 99);
      },
    );

    // What: Verifies isPreviewMode ignores backend streams, supports local
    //       DeviceValuesBatchUpdated, and updates locally on DeviceControlRequested
    //       without ever calling controllDevice.
    // Why:  PLAN Phase 2.2/2.4 requires sandboxed preview mode so template
    //       previews can simulate interactions without sending real hardware RPCs.
    test(
      'DSB-16: preview mode ignores service streams and never dispatches RPCs',
      () async {
        final bloc = DeviceStateBloc(
          deviceService: service,
          isPreviewMode: true,
          initialValues: const {'sim.1': 10},
        );
        addTearDown(bloc.close);

        service.batchController.add(const {'sim.1': 999, 'live.1': true});
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.getValue('sim.1'), 10);
        expect(bloc.state.getValue('live.1'), isNull);

        bloc.add(const DeviceValuesBatchUpdated({'sim.2': 'ok'}));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.getValue('sim.2'), 'ok');

        bloc.add(
          const DeviceControlRequested(deviceId: 'sim.1', value: '22,5'),
        );
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.getValue('sim.1'), 22.5);
        expect(service.controlCalls, isEmpty);
      },
    );

    // What: Verifies closing DeviceStateBloc cancels its subscription to
    //       deviceService.objectBatchValueStream.
    // Why:  PLAN Phase 2 targets eliminating Bloc/stream subscription leaks on
    //       disposal.
    test('DSB-17: closing bloc cancels stream subscription', () async {
      final bloc = DeviceStateBloc(deviceService: service);
      expect(service.batchController.hasListener, isTrue);

      await bloc.close();
      expect(service.batchController.hasListener, isFalse);

      expect(
        () => service.batchController.add(const {'after.close': true}),
        returnsNormally,
      );
    });
  });
}
