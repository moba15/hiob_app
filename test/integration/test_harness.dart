import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';
import 'package:smart_home/l10n/app_localizations.dart';
import 'package:smart_home/manager/file_manager.dart';
import 'package:smart_home/model/device/device_interface.dart';
import 'package:smart_home/repository/general_repository.dart';
import 'package:smart_home/services/device/device_service_interface.dart';
import 'package:smart_home/services/logging/logging_service.dart';
import 'package:smart_home/services/metadata/metadata_service.dart';

class RecordedControlCall {
  final String deviceId;
  final dynamic value;

  const RecordedControlCall(this.deviceId, this.value);
}

/// Backend-agnostic fake DeviceServiceInterface (returns plain DeviceInterface
/// instances, NOT IobrokerObject) for end-to-end Flutter integration tests.
class FakeIntegrationDeviceService
    implements DeviceServiceInterface<DeviceInterface> {
  final StreamController<Map<String, dynamic>> batchController =
      StreamController<Map<String, dynamic>>.broadcast();

  final Map<String, dynamic> values;
  final List<DeviceInterface> devices;
  final List<RecordedControlCall> controlCalls = [];
  Future<bool> Function(String deviceId, dynamic value)? onControl;

  FakeIntegrationDeviceService({
    Map<String, dynamic>? initialValues,
    List<DeviceInterface>? devices,
  }) : values = Map<String, dynamic>.from(initialValues ?? {}),
       devices = devices ?? const [];

  @override
  Stream<Map<String, dynamic>> get objectBatchValueStream =>
      batchController.stream;

  @override
  Map<String, dynamic> get currentValuesMap => values;

  @override
  Future<bool> controllDevice<T>({
    required String deviceId,
    required T value,
  }) async {
    controlCalls.add(RecordedControlCall(deviceId, value));
    if (onControl != null) {
      return onControl!(deviceId, value);
    }
    values[deviceId] = value;
    return true;
  }

  void pushBatch(Map<String, dynamic> batch) {
    values.addAll(batch);
    batchController.add(batch);
  }

  Future<void> dispose() => batchController.close();

  @override
  Future<void> fetchAndUpdateDevices() async {}

  @override
  Future<List<DeviceInterface>> getAllDevices({required int limit}) async =>
      devices.take(limit).toList();

  @override
  Future<DeviceInterface?> getDeviceById({required String id}) async {
    for (final d in devices) {
      if (d.id == id) return d;
    }
    return null;
  }

  @override
  T? getDeviceValue<T>({required DeviceInterface device}) =>
      values[device.id] as T?;

  @override
  Future<List<String>> getSelectableFilters() async => const [];

  @override
  void listenToDeviceChanges() {}

  @override
  List<String> get preDefinedFilters => const [];

  @override
  Future<List<DeviceInterface>> searchDevices({
    required String userQuery,
    Map<String, bool> filters = const {},
  }) async {
    final q = userQuery.toLowerCase();
    return devices
        .where(
          (d) =>
              d.id.toLowerCase().contains(q) ||
              (d.name?.toLowerCase().contains(q) ?? false),
        )
        .toList();
  }

  @override
  void updateFilters(List<String> filters) {}
}

Future<GeneralRepository> createTestGeneralRepository({
  int? screenColumns,
}) async {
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
  final repo = GeneralRepository(
    loggingService: logger,
    fileManager: fileManager,
    metadataService: metadataService,
  );
  repo.vibrateEnabled = false;
  repo.screenColumns = screenColumns;
  return repo;
}

/// Mounts [child] inside the same top-level provider topology as `_BootstrapApp`
/// (PLAN Phase 2.3): DeviceStateBloc & repositories provided ABOVE MaterialApp
/// so modal bottom sheets (CustomPopupmenu) and dialogs share them seamlessly.
Future<void> pumpHiobTestApp(
  WidgetTester tester, {
  required Widget child,
  required DeviceStateBloc deviceStateBloc,
  required DeviceServiceInterface deviceService,
  required GeneralRepository generalRepository,
  Size? surfaceSize,
}) async {
  if (surfaceSize != null) {
    tester.view.physicalSize = surfaceSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  await tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<DeviceServiceInterface>.value(value: deviceService),
        RepositoryProvider<GeneralRepository>.value(value: generalRepository),
      ],
      child: BlocProvider<DeviceStateBloc>.value(
        value: deviceStateBloc,
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: child),
        ),
      ),
    ),
  );
}
