import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/multiselection/custom_multiselection_widget.dart';
import 'package:smart_home/customwidgets/customwidgets_rework/multiselection/view/custom_multiselection_widget_view.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';
import 'package:smart_home/manager/file_manager.dart';
import 'package:smart_home/repository/custom_widget_repository.dart';
import 'package:smart_home/repository/general_repository.dart';
import 'package:smart_home/repository/screen_repository.dart';
import 'package:smart_home/screen/screen.dart';
import 'package:smart_home/services/connection/connection_service_interface.dart';
import 'package:smart_home/services/device/device_service_interface.dart';
import 'package:smart_home/services/impl/iobroker/notification_service.dart';
import 'package:smart_home/services/logging/logging_service.dart';
import 'package:smart_home/services/metadata/metadata_service.dart';
import 'package:smart_home/utils/icon_data_wrapper.dart';
import 'package:smart_home/view/main/main_screen.dart';

import '../../integration/test_harness.dart';

class _FakeConnectionService implements ConnectionServiceInterface {
  final StreamController<ConnectionStatus> _controller =
      StreamController<ConnectionStatus>.broadcast();
  ConnectionStatus _status = ConnectionStatus.loggedIn;

  @override
  Stream<ConnectionStatus> get connectionStatusStream => _controller.stream;

  @override
  Future<void> connect() async {}

  @override
  void disconnect() {}

  @override
  ConnectionStatus getConnectionStatus() => _status;

  @override
  T getGrpcClient<T>() => throw UnimplementedError();

  @override
  void reconnect({bool delayed = true, bool ignoreTries = false}) {}

  @override
  void changeConnectionStatus(ConnectionStatus status, {String? message}) {
    emitStatus(status);
  }

  @override
  Future<Uri> getUrl() async => Uri.parse('http://localhost');

  void emitStatus(ConnectionStatus status) {
    _status = status;
    _controller.add(status);
  }

  Future<void> dispose() => _controller.close();
}

class _FakeNotificationService implements NotificationServiceImpl {
  final StreamController<List<dynamic>> _controller =
      StreamController<List<dynamic>>.broadcast();

  @override
  Stream<List<dynamic>> get notificationStream => _controller.stream;

  @override
  int get unreadNotifications => 0;

  Future<void> dispose() => _controller.close();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() {
    WidgetRegistry.ensureInitialized();
  });

  Screen buildScreen(String id, String name, int index) {
    return Screen(
      id: id,
      name: name,
      iconWrapper: const IconWrapper(
        iconData: Icons.home,
        iconDataType: IconDataType.flutterIcons,
      ),
      index: index,
      widgetTemplates: const [],
      enabled: true,
    );
  }

  testWidgets(
    'MainView switches tabs cleanly after screen loads, connection updates, useBottomTabBar toggles, and screen count changes',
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
      final metadataService = await MetadataService.create();
      final generalRepo = GeneralRepository(
        loggingService: logger,
        fileManager: fileManager,
        metadataService: metadataService,
      )
        ..vibrateEnabled = false
        ..deviceID = 'test-device'
        ..ioBVersion = '1.0.0'
        ..deviceName = 'Test';
      final connectionService = _FakeConnectionService();
      final notificationService = _FakeNotificationService();
      final deviceService = FakeIntegrationDeviceService();
      final deviceStateBloc = DeviceStateBloc(deviceService: deviceService);

      final s1 = buildScreen('s1', 'Living Room', 0);
      final s2 = buildScreen('s2', 'Kitchen', 1);
      final s3 = buildScreen('s3', 'Garden', 2);

      final screenRepo = ScreenRepository(
        fileManager: fileManager,
        screens: [s1, s2],
        loggingService: logger,
      );
      screenRepo.loaded = true;
      final customWidgetRepo = CustomWidgetRepository(
        fileManager: fileManager,
        screenManager: screenRepo,
      );
      screenRepo.customWidgetManager = customWidgetRepo;

      addTearDown(() async {
        await deviceStateBloc.close();
        await deviceService.dispose();
        await connectionService.dispose();
        await notificationService.dispose();
      });

      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<ConnectionServiceInterface>.value(
              value: connectionService,
            ),
            RepositoryProvider<ScreenRepository>.value(value: screenRepo),
            RepositoryProvider<CustomWidgetRepository>.value(
              value: customWidgetRepo,
            ),
            RepositoryProvider<GeneralRepository>.value(value: generalRepo),
            RepositoryProvider<NotificationServiceImpl>.value(
              value: notificationService,
            ),
            RepositoryProvider<DeviceServiceInterface>.value(
              value: deviceService,
            ),
          ],
          child: BlocProvider<DeviceStateBloc>.value(
            value: deviceStateBloc,
            child: const MaterialApp(home: MainView()),
          ),
        ),
      );
      Future<void> pumpTabAnimation() async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));
        await tester.pump(const Duration(milliseconds: 250));
      }

      await pumpTabAnimation();

      // Emit multiple connection status rebuilds (used to duplicate listeners in MainViewBarTitle)
      connectionService.emitStatus(ConnectionStatus.connected);
      await tester.pump();
      connectionService.emitStatus(ConnectionStatus.loggedIn);
      await tester.pump();

      // Switch to Kitchen tab
      await tester.tap(find.widgetWithText(Tab, 'Kitchen'));
      await pumpTabAnimation();
      expect(
        find.descendant(
          of: find.byType(MainViewBarTitle),
          matching: find.text('Kitchen'),
        ),
        findsOneWidget,
      );

      // Toggle useBottomTabBar (moves TabBar from AppBar.bottom to bottomNavigationBar)
      generalRepo.updateUseBottomTabBar(true);
      await pumpTabAnimation();

      // Switch back to Living Room tab
      await tester.tap(find.widgetWithText(Tab, 'Living Room'));
      await pumpTabAnimation();
      expect(
        find.descendant(
          of: find.byType(MainViewBarTitle),
          matching: find.text('Living Room'),
        ),
        findsOneWidget,
      );

      // Change screens.length (2 -> 3) and switch to the new tab
      screenRepo.screens = [s1, s2, s3];
      screenRepo.screenStreamController.add(screenRepo.screens);
      await pumpTabAnimation();

      await tester.tap(find.widgetWithText(Tab, 'Garden'));
      await pumpTabAnimation();
      expect(
        find.descendant(
          of: find.byType(MainViewBarTitle),
          matching: find.text('Garden'),
        ),
        findsOneWidget,
      );

      // Shrink screens.length (3 -> 1) while on index 2 -> must clamp cleanly
      screenRepo.screens = [s1];
      screenRepo.screenStreamController.add(screenRepo.screens);
      await pumpTabAnimation();
      expect(
        find.descendant(
          of: find.byType(MainViewBarTitle),
          matching: find.text('Living Room'),
        ),
        findsOneWidget,
      );

      expect(tester.takeException(), isNull);
      // Advance past BlinkingWidget's 3-second timer so no pending timers remain
      await tester.pump(const Duration(seconds: 4));
    },
  );

  testWidgets(
    'CustomMultiselectionWidgetView does not overflow with long labels on narrow width',
    (tester) async {
      final deviceService = FakeIntegrationDeviceService(
        initialValues: {'dp.mode': 'unknown_very_long_backend_value_123456'},
      );
      final bloc = DeviceStateBloc(deviceService: deviceService);
      final generalRepo = await createTestGeneralRepository();

      addTearDown(() async {
        await bloc.close();
        await deviceService.dispose();
      });

      final widgetModel = CustomMultiselectionWidget(
        id: 'ms-overflow',
        name: 'Wallbox preisabhängiges Laden',
        dataPoint: 'dp.mode',
        selections: const {
          'a': 'Very Long Multiselection Option Label That Exceeds Width',
          'b': 'Short',
        },
      );

      await pumpHiobTestApp(
        tester,
        child: SizedBox(
          width: 300,
          child: CustomMultiselectionWidgetView(
            customMultiselectionWidget: widgetModel,
          ),
        ),
        deviceStateBloc: bloc,
        deviceService: deviceService,
        generalRepository: generalRepo,
        surfaceSize: const Size(320, 600),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );
}
