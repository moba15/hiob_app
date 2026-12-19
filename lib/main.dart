import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_home/customwidgets/registry/widget_manifest.dart';
import 'package:smart_home/device/state/bloc/device_state_bloc.dart';
import 'package:smart_home/services/cubit/manager_cubit.dart';
import 'package:provider/provider.dart';
import 'package:smart_home/di/injection.dart';
import 'package:smart_home/services/connection/connection_service_interface.dart';
import 'package:smart_home/services/device/device_service_interface.dart';

import 'package:smart_home/services/service_container.dart';
import 'package:smart_home/view/main/main_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'firebase_options.dart';
import 'app.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) => true;
  }
}

const String SUPABASE_URL = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'http://127.0.0.1:54321', // Local Dev URL
);

const String SUPABASE_ANON_KEY = String.fromEnvironment(
  'SUPABASE_ANON_KEY',
  defaultValue:
      'sb_publishable_ACJWlzQHlZjBrEguHvfOxg_3BJgxAaH', // Local Dev Key
);

void main() async {
  //TODO Fix this bug and run in zoned
  WidgetsFlutterBinding.ensureInitialized();
  WidgetRegistry.ensureInitialized();
  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isWindows)) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (e) {
      debugPrint('Firebase initialization failed: $e');
    }
  }
  HttpOverrides.global = MyHttpOverrides();
  await Supabase.initialize(url: SUPABASE_URL, anonKey: SUPABASE_ANON_KEY);
  runApp(const _BootstrapApp());
}

class _BootstrapApp extends StatefulWidget {
  const _BootstrapApp();

  @override
  State<_BootstrapApp> createState() => _BootstrapAppState();
}

class _BootstrapAppState extends State<_BootstrapApp> {
  static const Map<String, String> _labels = {
    'di': 'Dependency registration',
    'shared_preferences': 'Shared preferences',
    'logging_service': 'Logging service',
    'metadata_service': 'Metadata service',
    'file_manager': 'File manager',
    'general_manager': 'General manager',
    'screen_manager': 'Screen manager',
    'iobroker_manager': 'ioBroker manager',
    'connection_manager': 'Connection manager',
    'connection_manager_connect': 'Connection manager connect',
    'notification_manager': 'Notification manager',
    'settings_sync_manager': 'Settings sync manager',
    'theme_manager': 'Theme manager',
  };

  late final ServiceCubit managerCubit;
  ServiceContainer? _container;

  @override
  void initState() {
    super.initState();
    managerCubit = ServiceCubit(
      status: ServiceStatus.loading,
      services: _labels.entries
          .map(
            (entry) => ServiceLoadEntry(
              key: entry.key,
              label: entry.value,
              status: ServiceLoadStatus.pending,
            ),
          )
          .toList(growable: false),
    );
    _initialize();
  }

  @override
  void dispose() {
    managerCubit.close();
    super.dispose();
  }

  Future<void> _initialize() async {
    try {
      managerCubit.updateServiceStatus(
        key: 'di',
        label: _labels['di']!,
        status: ServiceLoadStatus.loading,
      );
      await configureDependencies();
      managerCubit.updateServiceStatus(
        key: 'di',
        label: _labels['di']!,
        status: ServiceLoadStatus.loaded,
      );

      final container = await ServiceContainer.create(
        onProgress: (key, status, error) {
          final mappedStatus = switch (status) {
            ServiceInitStatus.started => ServiceLoadStatus.loading,
            ServiceInitStatus.loaded => ServiceLoadStatus.loaded,
            ServiceInitStatus.failed => ServiceLoadStatus.failed,
          };
          managerCubit.updateServiceStatus(
            key: key,
            label: _labels[key] ?? key,
            status: mappedStatus,
            error: error,
          );
        },
      );
      if (!mounted) {
        return;
      }

      final showChangelogAtStartup =
          container.generalRepository.shouldShowChangelogOnStartup;

      setState(() {
        _container = container;
      });
      managerCubit.onStatusChange(
        showChangelogAtStartup
            ? ServiceStatus.changeLog
            : ServiceStatus.finished,
      );
    } catch (e) {
      managerCubit.setStartupError(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_container == null) {
      return BlocProvider.value(
        value: managerCubit,
        child: const MaterialApp(home: MainScreen()),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: managerCubit),
        BlocProvider<DeviceStateBloc>(
          create: (_) =>
              DeviceStateBloc(deviceService: _container!.deviceManager),
        ),
      ],
      child: MultiProvider(
        providers: [
          Provider.value(value: _container!),
          Provider.value(value: _container!.fileManager),
          Provider<DeviceServiceInterface>.value(
            value: _container!.deviceManager,
          ),
          Provider<ConnectionServiceInterface>.value(
            value: _container!.connectionService,
          ),
          Provider.value(value: _container!.ioBrokerManager),
          Provider.value(value: _container!.generalRepository),
          Provider.value(value: _container!.loggingService),
          Provider.value(value: _container!.customWidgetRepository),
          Provider.value(value: _container!.screenRepository),
          Provider.value(value: _container!.settingsSyncManager),
          Provider.value(value: _container!.themeRepository),
          Provider.value(value: _container!.notificationManager),
          Provider.value(value: _container!.connectionService),
        ],
        child: App(screenManager: _container!.screenRepository),
      ),
    );
  }
}
