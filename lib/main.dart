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
      child: AppServiceProviders(
        container: _container!,
        child: App(screenManager: _container!.screenRepository),
      ),
    );
  }
}

class AppServiceProviders extends StatelessWidget {
  final ServiceContainer container;
  final Widget child;

  const AppServiceProviders({
    super.key,
    required this.container,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: container),
        Provider.value(value: container.fileManager),
        Provider<DeviceServiceInterface>.value(value: container.deviceManager),
        Provider<ConnectionServiceInterface>.value(
          value: container.connectionService,
        ),
        Provider.value(value: container.ioBrokerManager),
        Provider.value(value: container.generalRepository),
        Provider.value(value: container.loggingService),
        Provider.value(value: container.metadataService),
        Provider.value(value: container.customWidgetRepository),
        Provider.value(value: container.screenRepository),
        Provider.value(value: container.settingsSyncManager),
        Provider.value(value: container.themeRepository),
        Provider.value(value: container.notificationManager),
      ],
      child: child,
    );
  }
}
