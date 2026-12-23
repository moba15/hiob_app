import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/value/custom_value_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/value/view/custom_value_widget_view.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';
import 'package:smart_home/services/device/device_service_interface.dart';

import '../../integration/test_harness.dart';

void main() {
  Future<void> pumpValueWidget(
    WidgetTester tester, {
    required CustomValueWidget widgetModel,
    Map<String, dynamic>? initialValues,
  }) async {
    final fakeService = FakeIntegrationDeviceService(
      initialValues: initialValues,
    );
    final bloc = DeviceStateBloc(deviceService: fakeService);
    addTearDown(() async {
      await bloc.close();
      await fakeService.dispose();
    });

    await tester.pumpWidget(
      RepositoryProvider<DeviceServiceInterface>.value(
        value: fakeService,
        child: BlocProvider<DeviceStateBloc>.value(
          value: bloc,
          child: MaterialApp(
            home: Scaffold(
              body: CustomValueWidgetView(customValueWidget: widgetModel),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  group('CustomValueWidgetView', () {
    testWidgets('renders safely when datapoint value is null', (tester) async {
      await pumpValueWidget(
        tester,
        widgetModel: CustomValueWidget(
          id: 'v1',
          name: 'Temp',
          dataPoint: 'sensor.temp',
          prefix: '~',
          suffix: '°C',
        ),
        initialValues: const {},
      );

      expect(find.text('Temp'), findsOneWidget);
      expect(find.text('~null°C'), findsOneWidget);
    });

    testWidgets('renders safely when datapoint value is a bool', (
      tester,
    ) async {
      await pumpValueWidget(
        tester,
        widgetModel: CustomValueWidget(
          id: 'v2',
          name: 'Flag',
          dataPoint: 'sensor.flag',
          prefix: '[',
          suffix: ']',
        ),
        initialValues: const {'sensor.flag': true},
      );

      expect(find.text('[true]'), findsOneWidget);
    });

    testWidgets('rounds double values and applies prefix/suffix', (
      tester,
    ) async {
      await pumpValueWidget(
        tester,
        widgetModel: CustomValueWidget(
          id: 'v3',
          name: 'Power',
          dataPoint: 'sensor.power',
          round: 1,
          suffix: ' W',
        ),
        initialValues: const {'sensor.power': 12.345},
      );

      expect(find.text('12.3 W'), findsOneWidget);
    });

    testWidgets('applies valueMapper before prefix/suffix', (tester) async {
      await pumpValueWidget(
        tester,
        widgetModel: CustomValueWidget(
          id: 'v4',
          name: 'Window',
          dataPoint: 'sensor.window',
          valueMapper: {'true': 'Open', 'false': 'Closed'},
          prefix: 'State: ',
        ),
        initialValues: const {'sensor.window': true},
      );

      expect(find.text('State: Open'), findsOneWidget);
    });

    testWidgets('tapping opens dialog safely for non-string values', (
      tester,
    ) async {
      await pumpValueWidget(
        tester,
        widgetModel: CustomValueWidget(
          id: 'v5',
          name: 'Counter',
          dataPoint: 'sensor.counter',
        ),
        initialValues: const {'sensor.counter': 42},
      );

      await tester.tap(find.byType(ListTile));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
    });
  });
}
