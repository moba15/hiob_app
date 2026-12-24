import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:smart_home/custom_theme/theme_repository.dart';
import 'package:smart_home/l10n/app_localizations.dart';
import 'package:smart_home/main.dart';
import 'package:smart_home/manager/file_manager.dart';
import 'package:smart_home/manager/samart_home/iobroker_manager.dart';
import 'package:smart_home/repository/custom_widget_repository.dart';
import 'package:smart_home/repository/general_repository.dart';
import 'package:smart_home/repository/notification_repository.dart';
import 'package:smart_home/repository/screen_repository.dart';
import 'package:smart_home/services/connection/connection_service_interface.dart';
import 'package:smart_home/services/impl/iobroker/device_manager.dart';
import 'package:smart_home/services/impl/iobroker/notification_service.dart';
import 'package:smart_home/services/impl/iobroker/settings_sync_manager.dart';
import 'package:smart_home/services/logging/logging_service.dart';
import 'package:smart_home/services/metadata/metadata_service.dart';
import 'package:smart_home/services/service_container.dart';
import 'package:smart_home/settings/view/main_settings_screen.dart';

class _FakeFileManager extends Fake implements FileManager {}

class _FakeDeviceService extends Fake implements IoBrokerDeviceService {}

class _FakeIoBrokerManager extends Fake implements IoBrokerManager {}

class _FakeGeneralRepository extends Fake implements GeneralRepository {}

class _FakeNotificationRepository extends Fake
    implements NotificationRepository {}

class _FakeConnectionService extends Fake
    implements ConnectionServiceInterface {}

class _FakeCustomWidgetRepository extends Fake
    implements CustomWidgetRepository {}

class _FakeScreenRepository extends Fake implements ScreenRepository {}

class _FakeSettingsSyncService extends Fake
    implements IoBrokerSettingsSyncService {}

class _FakeThemeRepository extends Fake implements ThemeRepository {}

class _FakeNotificationService extends Fake
    implements NotificationServiceImpl {}

class _FakeLoggingService extends Fake implements LoggingService {}

class _FakeServiceContainer implements ServiceContainer {
  @override
  final FileManager fileManager = _FakeFileManager();

  @override
  final IoBrokerDeviceService deviceManager = _FakeDeviceService();

  @override
  final IoBrokerManager ioBrokerManager = _FakeIoBrokerManager();

  @override
  final GeneralRepository generalRepository = _FakeGeneralRepository();

  @override
  final NotificationRepository notificationRepository =
      _FakeNotificationRepository();

  @override
  final ConnectionServiceInterface connectionService = _FakeConnectionService();

  @override
  final CustomWidgetRepository customWidgetRepository =
      _FakeCustomWidgetRepository();

  @override
  final ScreenRepository screenRepository = _FakeScreenRepository();

  @override
  final IoBrokerSettingsSyncService settingsSyncManager =
      _FakeSettingsSyncService();

  @override
  final ThemeRepository themeRepository = _FakeThemeRepository();

  @override
  final NotificationServiceImpl notificationManager =
      _FakeNotificationService();

  @override
  final LoggingService loggingService = _FakeLoggingService();

  @override
  final MetadataService metadataService;

  _FakeServiceContainer({required this.metadataService});
}

void main() {
  testWidgets(
    'AppServiceProviders exposes MetadataService so License Page opens from MainSettingsScreen',
    (tester) async {
      PackageInfo.setMockInitialValues(
        appName: 'HIoB',
        packageName: 'de.bachmaier.smart_home',
        version: '1.2.3',
        buildNumber: '42',
        buildSignature: '',
      );
      final metadataService = await MetadataService.create();
      final container = _FakeServiceContainer(metadataService: metadataService);

      await tester.pumpWidget(
        AppServiceProviders(
          container: container,
          child: const MaterialApp(
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: [Locale('en')],
            home: MainSettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('License Page'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('License Page'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('License Page'));
      await tester.pumpAndSettle();

      expect(find.byType(LicensePage), findsOneWidget);
      expect(find.text('1.2.3'), findsOneWidget);
    },
  );
}
