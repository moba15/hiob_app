import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/divisionline/custom_divisionline_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/slider/custom_slider_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/switch/custom_switch_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/table/custom_table_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/value/custom_value_widget.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';
import 'package:smart_home/customwidgets/widgets/group/custom_group_widget.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';
import 'package:smart_home/manager/file_manager.dart';
import 'package:smart_home/repository/custom_widget_repository.dart';
import 'package:smart_home/repository/general_repository.dart';
import 'package:smart_home/repository/screen_repository.dart';
import 'package:smart_home/screen/screen.dart';
import 'package:smart_home/screen/view/screen_view.dart';
import 'package:smart_home/services/logging/logging_service.dart';
import 'package:smart_home/services/metadata/metadata_service.dart';
import 'package:smart_home/utils/icon_data_wrapper.dart';

import 'test_harness.dart';

void main() {
  setUpAll(() {
    WidgetRegistry.ensureInitialized();
  });

  group('ScreenView Masonry Grid & Persistence Integration (PLAN Phases 1, 3 & 5)', () {
    // What: Verifies ScreenView renders mixed variable-height widgets
    //       (Switch, Slider, Value, DivisionLine, expandable CustomGroupWidget,
    //       PaginatedDataTable CustomTableWidget) inside a SliverMasonryGrid
    //       with stable ValueKey(widget.id) keys and zero overflow across phone
    //       and tablet/desktop viewports.
    // Why:  PLAN Phase 3.2/3.3 and §9 require SliverMasonryGrid without overflow
    //       on expandable groups or tables and stable ValueKeys on cards.
    testWidgets(
      'INT-09: ScreenView renders SliverMasonryGrid with ValueKeys across phone and desktop widths without overflow',
      (tester) async {
        final service = FakeIntegrationDeviceService(
          initialValues: {
            'dp.sw': 'true',
            'dp.sl': 40,
            'dp.val': 22.3,
            'dp.grp.sw': 'false',
            'dp.tbl': jsonEncode([
              {'device': 'Lamp', 'state': 'On'},
              {'device': 'Fan', 'state': 'Off'},
            ]),
          },
        );
        final bloc = DeviceStateBloc(deviceService: service);
        addTearDown(() async {
          await bloc.close();
          await service.dispose();
        });
        final generalRepo = await createTestGeneralRepository();

        final groupChild = CustomSwitchWidget(
          id: 'grp-sw-1',
          name: 'Group Lamp',
          dataPoint: 'dp.grp.sw',
        );
        final group = CustomGroupWidget(
          id: 'grp-living',
          name: 'Living Room Group',
          isExtended: false,
          templates: [groupChild],
        );
        final sw = CustomSwitchWidget(
          id: 'card-sw-1',
          name: 'Main Switch',
          dataPoint: 'dp.sw',
        );
        final sl = CustomSliderWidget(
          id: 'card-sl-1',
          name: 'Brightness',
          dataPoint: 'dp.sl',
        );
        final val = CustomValueWidget(
          id: 'card-val-1',
          name: 'Temp',
          dataPoint: 'dp.val',
          suffix: ' °C',
        );
        final line = CustomDivisionlineWidget(
          id: 'card-line-1',
          name: 'Separator',
          thickness: 2,
        );
        final table = CustomTableWidget(
          id: 'card-tbl-1',
          name: 'Status Table',
          header: 'Devices',
          dataPoint: 'dp.tbl',
          columns: {'device': 'Device', 'state': 'State'},
        );

        final screen = Screen(
          id: 'scr-home',
          name: 'Home',
          iconWrapper: const IconWrapper(),
          index: 0,
          widgetTemplates: [sw, sl, val, line, group, table],
          enabled: true,
        );

        // 1) Phone portrait viewport (400x900)
        await pumpHiobTestApp(
          tester,
          child: ScreenView(screen: screen),
          deviceStateBloc: bloc,
          deviceService: service,
          generalRepository: generalRepo,
          surfaceSize: const Size(400, 900),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SliverMasonryGrid), findsOneWidget);
        expect(find.byKey(const ValueKey('card-sw-1')), findsOneWidget);
        expect(find.byKey(const ValueKey('grp-living')), findsOneWidget);

        // Expand the group and verify child widget mounts with its own ValueKey
        await tester.tap(find.text('Living Room Group'));
        await tester.pumpAndSettle();
        expect(find.text('Group Lamp'), findsOneWidget);
        expect(find.byKey(const ValueKey('grp-sw-1')), findsOneWidget);
        expect(tester.takeException(), isNull);

        // 2) Wide tablet/desktop viewport (1200x900 -> multi-column masonry)
        tester.view.physicalSize = const Size(1200, 900);
        await tester.pumpAndSettle();

        expect(find.byType(SliverMasonryGrid), findsOneWidget);
        expect(find.text('Main Switch'), findsOneWidget);
        expect(find.text('Devices'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    // What: Verifies end-to-end persistence and live rendering: saves widgets,
    //       duplicates a template via copyTemplates, embeds a regular widget
    //       inside a CustomGroupWidget on a Screen, persists to SharedPreferences,
    //       reloads fresh repositories, and renders/interacts with ScreenView.
    // Why:  Exercises the full pipeline across FileManager -> CustomWidgetRepository
    //       -> ScreenRepository -> WidgetFactory -> ScreenView -> DeviceStateBloc
    //       (covering the bugs fixed in CustomGroupWidget.toJson & copyTemplates).
    testWidgets(
      'INT-10: End-to-end save, copy, group persistence, reload, and live ScreenView control',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        PackageInfo.setMockInitialValues(
          appName: 'HioB Test',
          packageName: 'de.bachmaier.smart_home',
          version: '0.1.0',
          buildNumber: '1',
          buildSignature: '',
        );
        final prefs = await SharedPreferences.getInstance();
        final logger = LoggingService();
        final fileManager = FileManager(pref: prefs, loggingService: logger);

        // Phase A: Author & persist templates and screen
        final screenRepo1 = ScreenRepository(
          fileManager: fileManager,
          screens: [],
          loggingService: logger,
        );
        final widgetRepo1 = CustomWidgetRepository(
          fileManager: fileManager,
          screenManager: screenRepo1,
        );
        screenRepo1.customWidgetManager = widgetRepo1;

        final mainSwitch = CustomSwitchWidget(
          id: 'persisted-sw-1',
          name: 'Porch Light',
          dataPoint: 'light.porch',
          sendIfOn: 'ON',
          sendIfOff: 'OFF',
        );
        await widgetRepo1.save(template: mainSwitch);
        widgetRepo1.copyTemplates([mainSwitch]);
        // Allow async writeJSONList inside copyTemplates to finish
        await tester.pump();

        expect(widgetRepo1.templates, hasLength(2));
        final copiedSwitch = widgetRepo1.templates.firstWhere(
          (t) => t.id != 'persisted-sw-1',
        );

        final group = CustomGroupWidget(
          id: 'persisted-grp-1',
          name: 'Outdoor',
          isExtended: true,
          templates: [mainSwitch],
        );
        final screen = Screen(
          id: 'persisted-scr-1',
          name: 'Dashboard',
          iconWrapper: const IconWrapper(),
          index: 0,
          widgetTemplates: [group, copiedSwitch],
          enabled: true,
        );
        screenRepo1.addScreen(screen);
        await tester.pump();

        // Phase B: Cold reload into brand-new repository instances
        final screenRepo2 = ScreenRepository(
          fileManager: fileManager,
          screens: [],
          loggingService: logger,
        );
        final widgetRepo2 = CustomWidgetRepository(
          fileManager: fileManager,
          screenManager: screenRepo2,
        );
        screenRepo2.customWidgetManager = widgetRepo2;

        await widgetRepo2.loadTemplates();
        final reloadedScreens = await screenRepo2.loadScreens();

        expect(widgetRepo2.templates, hasLength(2));
        expect(reloadedScreens, hasLength(1));

        // Phase C: Render reloaded Screen in ScreenView with live DeviceStateBloc
        final service = FakeIntegrationDeviceService(
          initialValues: {'light.porch': 'OFF'},
        );
        final bloc = DeviceStateBloc(deviceService: service);
        addTearDown(() async {
          await bloc.close();
          await service.dispose();
        });
        final metadataService = await MetadataService.create();
        final generalRepo = GeneralRepository(
          loggingService: logger,
          fileManager: fileManager,
          metadataService: metadataService,
        )..vibrateEnabled = false;

        await pumpHiobTestApp(
          tester,
          child: ScreenView(screen: reloadedScreens.single),
          deviceStateBloc: bloc,
          deviceService: service,
          generalRepository: generalRepo,
          surfaceSize: const Size(500, 900),
        );
        await tester.pumpAndSettle();

        // Both the grouped original switch and the copied switch render cleanly
        expect(find.text('Outdoor'), findsOneWidget);
        expect(find.text('Porch Light'), findsOneWidget);
        expect(find.text('Porch Light (Copy)'), findsOneWidget);

        // Toggling the grouped switch dispatches control and updates both
        final originalSwitch = find.descendant(
          of: find.widgetWithText(SwitchListTile, 'Porch Light'),
          matching: find.byType(Switch),
        );
        await tester.tap(originalSwitch);
        await tester.pumpAndSettle();

        expect(service.controlCalls, hasLength(1));
        expect(service.controlCalls.single.deviceId, 'light.porch');
        expect(service.controlCalls.single.value, 'ON');
      },
    );
  });
}
