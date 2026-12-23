import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home/customwidgets/custompopup/custom_popupmenu.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/button/custom_button_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/button/view/custom_button_widget_view.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/input/custom_input_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/input/view/custom_input_widget_view.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/multiselection/custom_multiselection_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/multiselection/view/custom_multiselection_widget_view.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/slider/custom_slider_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/slider/view/custom_slider_widget_view.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/switch/custom_switch_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/switch/view/custom_switch_widget_view.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/value/custom_value_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/value/view/custom_value_widget_view.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';
import 'package:smart_home/repository/general_repository.dart';

import 'test_harness.dart';

class _TestEnv {
  final FakeIntegrationDeviceService service;
  final DeviceStateBloc bloc;
  final GeneralRepository generalRepo;

  const _TestEnv(this.service, this.bloc, this.generalRepo);
}

Future<_TestEnv> _createEnv() async {
  final service = FakeIntegrationDeviceService(
    initialValues: {
      'light.kitchen': 'OFF',
      'light.popup': 'false',
      'sensor.temp': 21.567,
      'input.msg': 'hello',
      'slider.offset': -10,
      'btn.garage': false,
      'mode.hvac': 'eco',
    },
  );
  final bloc = DeviceStateBloc(deviceService: service);
  final generalRepo = await createTestGeneralRepository();
  addTearDown(() async {
    await bloc.close();
    await service.dispose();
  });
  return _TestEnv(service, bloc, generalRepo);
}

void main() {
  setUpAll(() {
    WidgetRegistry.ensureInitialized();
  });

  group('Dashboard Widgets <-> DeviceStateBloc Integration (PLAN Phases 2 & 4)', () {
    // What: Verifies toggling CustomSwitchWidgetView ON sends sendIfOn, toggling
    //       OFF sends sendIfOff (not sendIfOn), and a failed RPC rolls back the
    //       Switch UI state.
    // Why:  PLAN Phase 4.1 explicitly fixed the sendIfOff fallback typo in
    //       CustomSwitchWidgetView, and Phase 2.2 requires failed control RPCs
    //       to roll back optimistic UI updates.
    testWidgets(
      'INT-01: Switch toggles ON/OFF with custom payloads and rolls back on RPC failure',
      (tester) async {
        final env = await _createEnv();
        final sw = CustomSwitchWidget(
          id: 'sw-1',
          name: 'Kitchen',
          label: 'Kitchen Light',
          dataPoint: 'light.kitchen',
          sendIfOn: 'ON',
          sendIfOff: 'OFF',
        );

        await pumpHiobTestApp(
          tester,
          child: CustomSwitchWidgetView(customSwitchWidget: sw),
          deviceStateBloc: env.bloc,
          deviceService: env.service,
          generalRepository: env.generalRepo,
        );

        expect(find.text('Kitchen Light'), findsOneWidget);
        expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);

        // Toggle ON -> sends 'ON'
        await tester.tap(find.byType(Switch));
        await tester.pumpAndSettle();

        expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
        expect(env.service.controlCalls.last.deviceId, 'light.kitchen');
        expect(env.service.controlCalls.last.value, 'ON');

        // Toggle OFF -> MUST send 'OFF' (catches missing bloc.add / sendIfOff bugs)
        await tester.tap(find.byType(Switch));
        await tester.pumpAndSettle();

        expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
        expect(env.service.controlCalls.last.value, 'OFF');

        // Failed RPC -> Switch must roll back to OFF
        env.service.onControl = (_, _) async => false;
        await tester.tap(find.byType(Switch));
        await tester.pumpAndSettle();

        expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
      },
    );

    // What: Verifies long-pressing a widget opens its CustomPopupmenu modal
    //       bottom sheet, child widgets receive live DeviceStateBloc updates,
    //       and interacting with a popup child dispatches DeviceControlRequested.
    // Why:  PLAN Phase 2.3 & 4.7 moved DeviceStateBloc above MaterialApp and
    //       removed CustomPopupmenuView's redundant MultiBlocProvider; this
    //       verifies bottom sheets seamlessly share the centralized BLoC.
    testWidgets(
      'INT-02: Long-press CustomPopupmenu shares DeviceStateBloc and controls nested widgets',
      (tester) async {
        final env = await _createEnv();
        final sw = CustomSwitchWidget(
          id: 'sw-parent',
          name: 'Parent Light',
          dataPoint: 'light.kitchen',
          sendIfOn: 'ON',
          sendIfOff: 'OFF',
          customPopupmenu: CustomPopupmenu(
            entries: [
              PopupmenuEntry.widget(
                CustomSwitchWidget(
                  id: 'sw-child',
                  name: 'Popup Lamp',
                  dataPoint: 'light.popup',
                  sendIfOn: 'true',
                  sendIfOff: 'false',
                ),
              ),
              PopupmenuEntry.widget(
                CustomValueWidget(
                  id: 'val-child',
                  name: 'Popup Temp',
                  dataPoint: 'sensor.temp',
                  round: 1,
                  suffix: ' °C',
                ),
              ),
            ],
          ),
        );

        await pumpHiobTestApp(
          tester,
          child: CustomSwitchWidgetView(customSwitchWidget: sw),
          deviceStateBloc: env.bloc,
          deviceService: env.service,
          generalRepository: env.generalRepo,
        );

        // Long press opens popup bottom sheet
        await tester.longPress(find.text('Parent Light'));
        await tester.pumpAndSettle();

        expect(find.text('Popup Lamp'), findsOneWidget);
        expect(find.text('Popup Temp'), findsOneWidget);
        expect(find.textContaining('21.6'), findsOneWidget);

        // Live batch update reflects inside the open popup sheet
        env.service.pushBatch({'sensor.temp': 24.0});
        await tester.pumpAndSettle();
        expect(find.textContaining('24.0'), findsOneWidget);

        // Toggling the child switch inside the popup dispatches to DeviceStateBloc
        final popupSwitchTile = find.widgetWithText(
          SwitchListTile,
          'Popup Lamp',
        );
        final popupSwitch = find.descendant(
          of: popupSwitchTile,
          matching: find.byType(Switch),
        );
        await tester.tap(popupSwitch);
        await tester.pumpAndSettle();

        expect(
          env.service.controlCalls.any(
            (c) => c.deviceId == 'light.popup' && c.value == true,
          ),
          isTrue,
        );
      },
    );

    // What: Verifies CustomInputWidgetView dispatches immediately under
    //       CustomInputSendMethod.onChanged, waits for submit under onSubmitted,
    //       and preserves typed text when unrelated datapoints update.
    // Why:  PLAN Phase 4.5 requires moving TextEditingController into State and
    //       wiring CustomInputSendMethod.onChanged without losing user input.
    testWidgets(
      'INT-03: Input widget supports onChanged, onSubmitted, and preserves controller across unrelated updates',
      (tester) async {
        final env = await _createEnv();
        final liveInput = CustomInputWidget(
          id: 'in-live',
          name: 'Live Input',
          dataPoint: 'input.msg',
          customInputSendMethod: CustomInputSendMethod.onChanged,
          customInputDisplayConentType: CustomInputDisplayConentType.value,
        );

        await pumpHiobTestApp(
          tester,
          child: CustomInputWidgetView(
            key: const ValueKey('in-live'),
            customInputWidget: liveInput,
          ),
          deviceStateBloc: env.bloc,
          deviceService: env.service,
          generalRepository: env.generalRepo,
        );

        await tester.enterText(find.byType(TextField), 'updated');
        await tester.pumpAndSettle();

        expect(env.service.controlCalls, isNotEmpty);
        expect(env.service.controlCalls.last.deviceId, 'input.msg');
        expect(env.service.controlCalls.last.value, 'updated');

        // Switch to onSubmitted mode and verify typing alone does not send
        env.service.controlCalls.clear();
        final submitInput = CustomInputWidget(
          id: 'in-submit',
          name: 'Submit Input',
          dataPoint: 'input.msg',
          customInputSendMethod: CustomInputSendMethod.onSubmitted,
          customInputDisplayConentType: CustomInputDisplayConentType.noShow,
        );

        await pumpHiobTestApp(
          tester,
          child: CustomInputWidgetView(
            key: const ValueKey('in-submit'),
            customInputWidget: submitInput,
          ),
          deviceStateBloc: env.bloc,
          deviceService: env.service,
          generalRepository: env.generalRepo,
        );

        await tester.tap(find.byType(TextField));
        await tester.enterText(find.byType(TextField), 'draft text');
        await tester.pump();
        expect(env.service.controlCalls, isEmpty);

        // Unrelated datapoint update must not clear draft text in controller
        env.service.pushBatch({'light.kitchen': 'ON'});
        await tester.pump();
        expect(find.text('draft text'), findsOneWidget);

        // Submitting dispatches the control command
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();

        expect(env.service.controlCalls, hasLength(1));
        expect(env.service.controlCalls.single.value, 'draft text');
      },
    );

    // What: Verifies CustomSliderWidgetView renders a negative range (-20..20)
    //       with a label and reacts to live DeviceStateBloc batch updates.
    // Why:  PLAN Phase 4.2 migrated Slider to DeviceStateBloc and README
    //       0.0.701/0.0.706 added slider labels and negative slider values.
    testWidgets(
      'INT-04: Slider renders negative values with label and updates live from BLoC',
      (tester) async {
        final env = await _createEnv();
        final slider = CustomSliderWidget(
          id: 'sl-neg',
          name: 'Temp Offset',
          label: 'Offset',
          dataPoint: 'slider.offset',
          min: -20,
          max: 20,
          step: 5,
          customSliderWidgetUpdateStrategy:
              CustomSliderWidgetUpdateStrategy.onFinish,
        );

        await pumpHiobTestApp(
          tester,
          child: CustomSliderWidgetView(customSliderWidget: slider),
          deviceStateBloc: env.bloc,
          deviceService: env.service,
          generalRepository: env.generalRepo,
        );

        expect(find.text('Offset'), findsOneWidget);
        expect(tester.widget<Slider>(find.byType(Slider)).value, -10.0);

        // Push a new negative value via batch stream
        env.service.pushBatch({'slider.offset': -15});
        await tester.pumpAndSettle();

        expect(tester.widget<Slider>(find.byType(Slider)).value, -15.0);
      },
    );

    // What: Verifies CustomValueWidgetView applies rounding, prefix/suffix, and
    //       valueMapper overrides dynamically as DeviceStateBloc updates arrive.
    // Why:  PLAN Phase 4.4 migrated Value widget to DeviceStateBloc and README
    //       0.0.702/0.0.703 fixed value mapping, units, and rounding.
    testWidgets(
      'INT-05: Value widget formats rounded units and applies valueMapper on live updates',
      (tester) async {
        final env = await _createEnv();
        final valWidget = CustomValueWidget(
          id: 'val-1',
          name: 'Temperature',
          label: 'Room Temp',
          dataPoint: 'sensor.temp',
          prefix: '~',
          suffix: ' °C',
          round: 1,
          valueMapper: {'999': 'Sensor Fault'},
        );

        await pumpHiobTestApp(
          tester,
          child: CustomValueWidgetView(customValueWidget: valWidget),
          deviceStateBloc: env.bloc,
          deviceService: env.service,
          generalRepository: env.generalRepo,
        );

        expect(find.text('Room Temp'), findsOneWidget);
        expect(find.textContaining('~21.6 °C'), findsOneWidget);

        // Update to mapped sentinel value
        env.service.pushBatch({'sensor.temp': 999});
        await tester.pumpAndSettle();

        expect(find.textContaining('Sensor Fault'), findsOneWidget);
      },
    );

    // What: Verifies CustomButtonWidgetView renders label/buttonLabel and
    //       dispatches DeviceControlRequested through the shared DeviceStateBloc.
    // Why:  PLAN Phase 4.3 eliminated the double DataPointBloc build-time leak
    //       in CustomButtonWidgetView in favor of shared DeviceStateBloc.
    testWidgets(
      'INT-06: Button widget dispatches control command through shared DeviceStateBloc',
      (tester) async {
        final env = await _createEnv();
        final btn = CustomButtonWidget(
          id: 'btn-1',
          name: 'Garage',
          label: 'Garage Door',
          buttonLabel: 'Trigger',
          dataPoint: 'btn.garage',
        );

        await pumpHiobTestApp(
          tester,
          child: CustomButtonWidgetView(customButtonWidget: btn),
          deviceStateBloc: env.bloc,
          deviceService: env.service,
          generalRepository: env.generalRepo,
        );

        expect(find.text('Garage Door'), findsOneWidget);
        expect(find.text('Trigger'), findsOneWidget);

        await tester.tap(find.text('Trigger'));
        await tester.pumpAndSettle();

        expect(
          env.service.controlCalls.any((c) => c.deviceId == 'btn.garage'),
          isTrue,
        );
      },
    );

    // What: Verifies CustomMultiselectionWidgetView displays the mapped label
    //       for the current state and dispatches the selected key on change.
    // Why:  PLAN Phase 4.5 migrated Multiselection to DeviceStateBloc and README
    //       0.0.702/0.0.703 covers multiselection interaction & ordering.
    testWidgets(
      'INT-07: Multiselection displays active option and dispatches selected key',
      (tester) async {
        final env = await _createEnv();
        final ms = CustomMultiselectionWidget(
          id: 'ms-1',
          name: 'HVAC',
          label: 'HVAC Mode',
          dataPoint: 'mode.hvac',
          selections: {'eco': 'Eco', 'comfort': 'Comfort', 'off': 'Off'},
          dropdownMenuMode: DropdownMenuMode.dropdown,
        );

        await pumpHiobTestApp(
          tester,
          child: CustomMultiselectionWidgetView(customMultiselectionWidget: ms),
          deviceStateBloc: env.bloc,
          deviceService: env.service,
          generalRepository: env.generalRepo,
        );

        expect(find.text('HVAC Mode'), findsOneWidget);
        expect(find.text('Eco'), findsOneWidget);

        // Open dropdown and select 'Comfort'
        await tester.tap(find.text('Eco'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Comfort').last);
        await tester.pumpAndSettle();

        expect(env.service.controlCalls, isNotEmpty);
        expect(env.service.controlCalls.last.deviceId, 'mode.hvac');
        expect(env.service.controlCalls.last.value, 'comfort');
      },
    );

    // What: Verifies updating datapoint A updates widget A without altering
    //       widget B's rendered state under a shared DeviceStateBloc.
    // Why:  PLAN Phase 2 & Phase 4.0 require isolated state updates per device
    //       ID when multiple widgets share the centralized DeviceStateBloc.
    testWidgets(
      'INT-08: Batch update to one datapoint updates only its bound widget',
      (tester) async {
        final env = await _createEnv();
        final sw1 = CustomSwitchWidget(
          id: 'sw-a',
          name: 'Light A',
          dataPoint: 'light.kitchen',
          sendIfOn: 'ON',
          sendIfOff: 'OFF',
        );
        final sw2 = CustomSwitchWidget(
          id: 'sw-b',
          name: 'Light B',
          dataPoint: 'light.popup',
          sendIfOn: 'true',
          sendIfOff: 'false',
        );

        await pumpHiobTestApp(
          tester,
          child: Column(
            children: [
              CustomSwitchWidgetView(customSwitchWidget: sw1),
              CustomSwitchWidgetView(customSwitchWidget: sw2),
            ],
          ),
          deviceStateBloc: env.bloc,
          deviceService: env.service,
          generalRepository: env.generalRepo,
        );

        final switchAFinder = find.descendant(
          of: find.widgetWithText(SwitchListTile, 'Light A'),
          matching: find.byType(Switch),
        );
        final switchBFinder = find.descendant(
          of: find.widgetWithText(SwitchListTile, 'Light B'),
          matching: find.byType(Switch),
        );

        expect(tester.widget<Switch>(switchAFinder).value, isFalse);
        expect(tester.widget<Switch>(switchBFinder).value, isFalse);

        // Update only light.kitchen
        env.service.pushBatch({'light.kitchen': 'ON'});
        await tester.pumpAndSettle();

        expect(tester.widget<Switch>(switchAFinder).value, isTrue);
        expect(tester.widget<Switch>(switchBFinder).value, isFalse);
      },
    );
  });
}
